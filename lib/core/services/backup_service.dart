import 'dart:convert';

import 'storage_service.dart';

class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  static const _keys = [
    'sp_courses',
    'sp_tasks',
    'sp_schedule_v2',
    'sp_coins',
    'sp_owned_items',
    'sp_active_theme',
    'sp_active_background',
    'sp_active_skin',
    'sp_pomodoro_focus_min',
    'sp_pomodoro_short_min',
    'sp_pomodoro_long_min',
    'sp_pomodoro_sessions',
    'sp_pomodoro_total_min',
  ];

  Future<Map<String, dynamic>> exportAll() async {
    final data = <String, dynamic>{'backupDate': DateTime.now().toIso8601String(), 'app': 'study_planner'};
    for (final key in _keys) {
      final str = await StorageService.instance.getString(key);
      if (str != null) {
        data[key] = str;
        continue;
      }
      final intVal = await StorageService.instance.getInt(key);
      if (intVal != null) data[key] = intVal;
      final list = await StorageService.instance.getStringList(key);
      if (list != null) data[key] = list;
    }
    return data;
  }

  Future<void> restoreFromJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Invalid backup format');
    }

    for (final key in _keys) {
      if (!decoded.containsKey(key)) continue;
      final value = decoded[key];
      if (value is String) {
        await StorageService.instance.saveString(key, value);
      } else if (value is int) {
        await StorageService.instance.saveInt(key, value);
      } else if (value is List) {
        await StorageService.instance.saveStringList(key, value.cast<String>());
      }
    }
  }
}
