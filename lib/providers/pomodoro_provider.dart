import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/pomodoro_model.dart';
import 'task_provider.dart';

class PomodoroProvider extends ChangeNotifier {
  PomodoroSettings _settings = const PomodoroSettings();
  PomodoroMode _mode = PomodoroMode.focus;
  int _remainingSeconds = 25 * 60;
  bool _isRunning = false;
  int _completedCycles = 0;
  String? _activeTaskId;
  String? _activeTaskTitle;
  Timer? _timer;
  List<PomodoroSession> _sessions = [];
  final Uuid _uuid = const Uuid();

  // Reference to task provider for logging focus time
  TaskProvider? taskProvider;

  PomodoroSettings get settings => _settings;
  PomodoroMode get mode => _mode;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get completedCycles => _completedCycles;
  String? get activeTaskId => _activeTaskId;
  String? get activeTaskTitle => _activeTaskTitle;
  List<PomodoroSession> get sessions => _sessions;

  int get totalSecondsForCurrentMode {
    switch (_mode) {
      case PomodoroMode.focus:
        return _settings.focusMinutes * 60;
      case PomodoroMode.shortBreak:
        return _settings.shortBreakMinutes * 60;
      case PomodoroMode.longBreak:
        return _settings.longBreakMinutes * 60;
    }
  }

  double get progress {
    final total = totalSecondsForCurrentMode;
    if (total == 0) return 0.0;
    return 1.0 - (_remainingSeconds / total);
  }

  String get formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void initialize({
    PomodoroSettings? settings,
    List<PomodoroSession>? sessions,
  }) {
    if (settings != null) _settings = settings;
    if (sessions != null) _sessions = List.from(sessions);
    _resetTimerForMode(_mode);
    notifyListeners();
  }

  void setActiveTask(String? taskId, String? taskTitle) {
    _activeTaskId = taskId;
    _activeTaskTitle = taskTitle;
    notifyListeners();
  }

  void setMode(PomodoroMode newMode) {
    _timer?.cancel();
    _isRunning = false;
    _mode = newMode;
    _resetTimerForMode(newMode);
    notifyListeners();
  }

  void _resetTimerForMode(PomodoroMode targetMode) {
    switch (targetMode) {
      case PomodoroMode.focus:
        _remainingSeconds = _settings.focusMinutes * 60;
        break;
      case PomodoroMode.shortBreak:
        _remainingSeconds = _settings.shortBreakMinutes * 60;
        break;
      case PomodoroMode.longBreak:
        _remainingSeconds = _settings.longBreakMinutes * 60;
        break;
    }
  }

  void startTimer() {
    if (_isRunning) return;
    _isRunning = true;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _onSessionComplete();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _isRunning = false;
    _resetTimerForMode(_mode);
    notifyListeners();
  }

  void skipTimer() {
    _timer?.cancel();
    _isRunning = false;
    _onSessionComplete(isSkip: true);
  }

  void _onSessionComplete({bool isSkip = false}) {
    _timer?.cancel();
    _isRunning = false;

    if (!isSkip && _mode == PomodoroMode.focus) {
      _completedCycles++;
      final duration = _settings.focusMinutes;

      // Record session
      final session = PomodoroSession(
        id: _uuid.v4(),
        taskId: _activeTaskId,
        taskTitle: _activeTaskTitle ?? 'Focus Session',
        durationMinutes: duration,
        completedAt: DateTime.now(),
      );
      _sessions.insert(0, session);

      // Log spent minutes to task
      if (_activeTaskId != null && taskProvider != null) {
        taskProvider!.addSpentMinutes(_activeTaskId!, duration);
      }

      // Transition to break
      if (_completedCycles % _settings.cyclesBeforeLongBreak == 0) {
        _mode = PomodoroMode.longBreak;
      } else {
        _mode = PomodoroMode.shortBreak;
      }
    } else if (!isSkip) {
      // Finished break -> back to focus
      _mode = PomodoroMode.focus;
    } else {
      // Skipped
      if (_mode == PomodoroMode.focus) {
        _mode = PomodoroMode.shortBreak;
      } else {
        _mode = PomodoroMode.focus;
      }
    }

    _resetTimerForMode(_mode);
    notifyListeners();
  }

  void updateSettings(PomodoroSettings newSettings) {
    _settings = newSettings;
    if (!_isRunning) {
      _resetTimerForMode(_mode);
    }
    notifyListeners();
  }

  int get todayFocusMinutes {
    final now = DateTime.now();
    final todaySessions = _sessions.where((s) =>
        s.completedAt.year == now.year &&
        s.completedAt.month == now.month &&
        s.completedAt.day == now.day);
    return todaySessions.fold<int>(0, (sum, s) => sum + s.durationMinutes);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
