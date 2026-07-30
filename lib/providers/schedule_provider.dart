import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/schedule_weekday.dart';
import '../core/services/storage_service.dart';
import '../models/schedule_entry.dart';

class ScheduleProvider extends ChangeNotifier {
  static const _storageKey = 'sp_schedule_v2';

  final _uuid = const Uuid();
  List<ScheduleEntry> _entries = [];
  DateTime _selectedDate = DateTime.now();
  bool _loaded = false;

  List<ScheduleEntry> get entries => List.unmodifiable(_entries);
  DateTime get selectedDate => _selectedDate;
  bool get isLoaded => _loaded;

  List<ScheduleEntry> entriesForDate(DateTime date) {
    final weekday = ScheduleWeekday.indexOf(date);
    return _entries.where((e) => e.weekday == weekday).toList()
      ..sort((a, b) {
        final cmp = a.startHour.compareTo(b.startHour);
        return cmp != 0 ? cmp : a.startMinute.compareTo(b.startMinute);
      });
  }

  List<ScheduleEntry> get selectedDayEntries => entriesForDate(_selectedDate);

  Future<void> reload() async {
    _loaded = false;
    await init();
  }

  Future<void> init() async {
    if (_loaded) return;
    final raw = await StorageService.instance.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      _entries = StorageService.decodeList(raw).map(ScheduleEntry.fromJson).toList();
      final demoCount = _entries.where((e) => e.id.startsWith('demo_')).length;
      if (demoCount > 0) {
        _entries.removeWhere((e) => e.id.startsWith('demo_'));
        await _save();
      }
    }
    _loaded = true;
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = ScheduleWeekday.dateOnly(date);
    notifyListeners();
  }

  void goToToday() {
    selectDate(DateTime.now());
  }

  Future<ScheduleEntry> addEntry({
    required String courseId,
    required String title,
    required int weekday,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
    required String colorHex,
  }) async {
    final entry = ScheduleEntry(
      id: _uuid.v4(),
      courseId: courseId,
      title: title,
      weekday: weekday,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute,
      colorHex: colorHex,
    );
    _entries.add(entry);
    await _save();
    notifyListeners();
    return entry;
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> updateEntry(ScheduleEntry entry) async {
    final i = _entries.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    _entries[i] = entry;
    await _save();
    notifyListeners();
  }

  Future<void> deleteEntriesForCourse(String courseId) async {
    final before = _entries.length;
    _entries.removeWhere((e) => e.courseId == courseId);
    if (_entries.length != before) {
      await _save();
      notifyListeners();
    }
  }

  Future<void> syncCourseMetadata({
    required String courseId,
    required String title,
    required String colorHex,
  }) async {
    var changed = false;
    for (var i = 0; i < _entries.length; i++) {
      if (_entries[i].courseId == courseId) {
        _entries[i] = _entries[i].copyWith(title: title, colorHex: colorHex);
        changed = true;
      }
    }
    if (changed) {
      await _save();
      notifyListeners();
    }
  }

  int countEntriesForCourse(String courseId) =>
      _entries.where((e) => e.courseId == courseId).length;

  Future<void> _save() async {
    await StorageService.instance.saveString(
      _storageKey,
      StorageService.encodeList(_entries.map((e) => e.toJson()).toList()),
    );
  }
}
