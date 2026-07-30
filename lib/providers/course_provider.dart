import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/services/storage_service.dart';
import '../models/course.dart';

class CourseProvider extends ChangeNotifier {
  static const _storageKey = 'sp_courses';

  final _uuid = const Uuid();
  List<Course> _courses = [];
  bool _loaded = false;

  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoaded => _loaded;

  Future<void> reload() async {
    _loaded = false;
    await init();
  }

  Future<void> init() async {
    if (_loaded) return;
    final raw = await StorageService.instance.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      _courses = StorageService.decodeList(raw).map(Course.fromJson).toList();
    }
    _loaded = true;
    notifyListeners();
  }

  Course? findById(String? id) {
    if (id == null) return null;
    for (final c in _courses) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<Course> addCourse({
    required String name,
    String? instructor,
    String colorHex = '#E3F2FD',
  }) async {
    final course = Course(
      id: _uuid.v4(),
      name: name,
      colorHex: colorHex,
      instructor: instructor,
      createdAt: DateTime.now(),
    );
    _courses.add(course);
    await _save();
    notifyListeners();
    return course;
  }

  Future<void> updateCourse(Course course) async {
    final i = _courses.indexWhere((c) => c.id == course.id);
    if (i >= 0) {
      _courses[i] = course;
      await _save();
      notifyListeners();
    }
  }

  Future<void> deleteCourse(String id) async {
    _courses.removeWhere((c) => c.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    await StorageService.instance.saveString(
      _storageKey,
      StorageService.encodeList(_courses.map((c) => c.toJson()).toList()),
    );
  }
}
