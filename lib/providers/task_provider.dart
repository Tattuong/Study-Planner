import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/services/notification_service.dart';
import '../core/services/storage_service.dart';
import '../models/task.dart';

enum TaskFilter { yesterday, today, tomorrow, next7days, all }

class TaskProvider extends ChangeNotifier {
  static const _storageKey = 'sp_tasks';

  final _uuid = const Uuid();
  List<StudyTask> _tasks = [];
  TaskFilter _filter = TaskFilter.today;
  bool _loaded = false;

  List<StudyTask> get tasks => List.unmodifiable(_tasks);
  TaskFilter get filter => _filter;
  bool get isLoaded => _loaded;

  List<StudyTask> get filteredTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks.where((t) {
      final due = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      return switch (_filter) {
        TaskFilter.yesterday => due == today.subtract(const Duration(days: 1)),
        TaskFilter.today => due == today,
        TaskFilter.tomorrow => due == today.add(const Duration(days: 1)),
        TaskFilter.next7days => !due.isBefore(today) && due.isBefore(today.add(const Duration(days: 8))),
        TaskFilter.all => true,
      };
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        return a.dueDate.compareTo(b.dueDate);
      });
  }

  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get totalCount => _tasks.length;

  double get progressPercent {
    if (_tasks.isEmpty) return 0;
    return completedCount / totalCount;
  }

  int get todayCompletedCount {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks.where((t) {
      final due = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      return t.isCompleted && due == today;
    }).length;
  }

  Future<void> reload() async {
    _loaded = false;
    await init();
  }

  Future<void> init() async {
    if (_loaded) return;
    final raw = await StorageService.instance.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      _tasks = StorageService.decodeList(raw).map(StudyTask.fromJson).toList();
    }
    _loaded = true;
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> _syncReminder(StudyTask task) async {
    try {
      if (task.hasReminder && task.reminderAt != null) {
        await NotificationService.instance.scheduleTaskReminder(
          id: task.id.hashCode,
          title: task.title,
          body: task.description ?? 'Study task reminder',
          scheduled: task.reminderAt!,
        );
      } else {
        await NotificationService.instance.cancelReminder(task.id.hashCode);
      }
    } catch (e) {
      debugPrint('Task reminder sync failed: $e');
    }
  }

  Future<StudyTask> addTask({
    required String title,
    String? description,
    String? courseId,
    required DateTime dueDate,
    TaskPriority priority = TaskPriority.medium,
    bool hasReminder = false,
    DateTime? reminderAt,
  }) async {
    final task = StudyTask(
      id: _uuid.v4(),
      title: title,
      description: description,
      courseId: courseId,
      dueDate: dueDate,
      priority: priority,
      hasReminder: hasReminder,
      reminderAt: reminderAt,
      createdAt: DateTime.now(),
    );
    _tasks.add(task);
    await _save();
    await _syncReminder(task);
    notifyListeners();
    return task;
  }

  Future<void> toggleComplete(String id) async {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) return;
    _tasks[i] = _tasks[i].copyWith(isCompleted: !_tasks[i].isCompleted);
    await _save();
    notifyListeners();
  }

  Future<void> updateTask(StudyTask task) async {
    final i = _tasks.indexWhere((t) => t.id == task.id);
    if (i < 0) return;
    _tasks[i] = task;
    await _save();
    await _syncReminder(task);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await NotificationService.instance.cancelReminder(id.hashCode);
    _tasks.removeWhere((t) => t.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    await StorageService.instance.saveString(
      _storageKey,
      StorageService.encodeList(_tasks.map((t) => t.toJson()).toList()),
    );
  }
}
