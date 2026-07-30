import 'dart:async';

import 'package:flutter/material.dart';

import '../core/services/storage_service.dart';

enum PomodoroPhase { focus, shortBreak, longBreak }

class PomodoroProvider extends ChangeNotifier {
  static const _focusKey = 'sp_pomodoro_focus_min';
  static const _shortBreakKey = 'sp_pomodoro_short_min';
  static const _longBreakKey = 'sp_pomodoro_long_min';
  static const _sessionsKey = 'sp_pomodoro_sessions';
  static const _totalMinutesKey = 'sp_pomodoro_total_min';

  Timer? _timer;
  PomodoroPhase _phase = PomodoroPhase.focus;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  int _completedSessions = 0;
  int _totalFocusMinutes = 0;
  int _focusMinutes = 25;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;
  int _sessionInCycle = 0;

  PomodoroPhase get phase => _phase;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get completedSessions => _completedSessions;
  int get totalFocusMinutes => _totalFocusMinutes;
  int get focusMinutes => _focusMinutes;
  int get shortBreakMinutes => _shortBreakMinutes;
  int get longBreakMinutes => _longBreakMinutes;

  String get phaseLabel => switch (_phase) {
        PomodoroPhase.focus => 'Focus',
        PomodoroPhase.shortBreak => 'Short Break',
        PomodoroPhase.longBreak => 'Long Break',
      };

  double get progress {
    final total = switch (_phase) {
      PomodoroPhase.focus => _focusMinutes * 60,
      PomodoroPhase.shortBreak => _shortBreakMinutes * 60,
      PomodoroPhase.longBreak => _longBreakMinutes * 60,
    };
    if (total == 0) return 0;
    return 1 - (_remainingSeconds / total);
  }

  Future<void> reload() async {
    await init();
  }

  Future<void> init() async {
    _focusMinutes = await StorageService.instance.getInt(_focusKey) ?? 25;
    _shortBreakMinutes = await StorageService.instance.getInt(_shortBreakKey) ?? 5;
    _longBreakMinutes = await StorageService.instance.getInt(_longBreakKey) ?? 15;
    _completedSessions = await StorageService.instance.getInt(_sessionsKey) ?? 0;
    _totalFocusMinutes = await StorageService.instance.getInt(_totalMinutesKey) ?? 0;
    _resetPhase(PomodoroPhase.focus);
    notifyListeners();
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    _isRunning = false;
    _resetPhase(_phase);
    notifyListeners();
  }

  void skip() {
    _timer?.cancel();
    _isRunning = false;
    _onPhaseComplete();
  }

  Future<void> setDurations({int? focus, int? shortBreak, int? longBreak}) async {
    if (focus != null) {
      _focusMinutes = focus;
      await StorageService.instance.saveInt(_focusKey, focus);
    }
    if (shortBreak != null) {
      _shortBreakMinutes = shortBreak;
      await StorageService.instance.saveInt(_shortBreakKey, shortBreak);
    }
    if (longBreak != null) {
      _longBreakMinutes = longBreak;
      await StorageService.instance.saveInt(_longBreakKey, longBreak);
    }
    if (!_isRunning) _resetPhase(_phase);
    notifyListeners();
  }

  void _tick() {
    if (_remainingSeconds > 0) {
      _remainingSeconds--;
      notifyListeners();
      return;
    }
    _onPhaseComplete();
  }

  Future<void> _onPhaseComplete() async {
    if (_phase == PomodoroPhase.focus) {
      _completedSessions++;
      _sessionInCycle++;
      _totalFocusMinutes += _focusMinutes;
      await StorageService.instance.saveInt(_sessionsKey, _completedSessions);
      await StorageService.instance.saveInt(_totalMinutesKey, _totalFocusMinutes);

      if (_sessionInCycle >= 4) {
        _sessionInCycle = 0;
        _resetPhase(PomodoroPhase.longBreak);
      } else {
        _resetPhase(PomodoroPhase.shortBreak);
      }
    } else {
      _resetPhase(PomodoroPhase.focus);
    }
    _isRunning = false;
    notifyListeners();
  }

  void _resetPhase(PomodoroPhase phase) {
    _phase = phase;
    _remainingSeconds = switch (phase) {
      PomodoroPhase.focus => _focusMinutes * 60,
      PomodoroPhase.shortBreak => _shortBreakMinutes * 60,
      PomodoroPhase.longBreak => _longBreakMinutes * 60,
    };
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
