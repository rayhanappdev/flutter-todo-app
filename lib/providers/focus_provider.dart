import 'dart:async';

import 'package:material_ui/material_ui.dart';

enum FocusPhase { focus, shortBreak, longBreak }

/// Genuinely working Pomodoro timer: 25/5 presets (also 15/3, 50/10),
/// start/pause/reset, phase auto-advance and completed-session count.
/// Optionally tied to a task title.
class FocusProvider extends ChangeNotifier {
  FocusProvider();

  static const List<(int, int)> presets = [(15, 3), (25, 5), (50, 10)];

  int _presetIndex = 1;
  FocusPhase _phase = FocusPhase.focus;
  Duration _remaining = const Duration(minutes: 25);
  Timer? _timer;
  int _completedSessions = 0;
  String? _taskTitle;

  int get presetIndex => _presetIndex;
  FocusPhase get phase => _phase;
  Duration get remaining => _remaining;
  bool get running => _timer != null;
  int get completedSessions => _completedSessions;
  String? get taskTitle => _taskTitle;

  Duration get phaseTotal => switch (_phase) {
        FocusPhase.focus => Duration(minutes: presets[_presetIndex].$1),
        FocusPhase.shortBreak => Duration(minutes: presets[_presetIndex].$2),
        FocusPhase.longBreak => Duration(minutes: presets[_presetIndex].$2 * 3),
      };

  double get progress {
    final total = phaseTotal.inSeconds;
    if (total == 0) return 0;
    return 1 - (_remaining.inSeconds / total).clamp(0, 1);
  }

  String get phaseLabel => switch (_phase) {
        FocusPhase.focus => 'Focus',
        FocusPhase.shortBreak => 'Short break',
        FocusPhase.longBreak => 'Long break',
      };

  void attachTask(String? title) {
    _taskTitle = title;
    notifyListeners();
  }

  void setPreset(int index) {
    if (index < 0 || index >= presets.length) return;
    _presetIndex = index;
    pause();
    _phase = FocusPhase.focus;
    _remaining = phaseTotal;
    notifyListeners();
  }

  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void reset() {
    pause();
    _phase = FocusPhase.focus;
    _remaining = phaseTotal;
    notifyListeners();
  }

  /// One second of countdown; separated so tests can drive it directly.
  void tick() {
    if (_remaining > const Duration(seconds: 1)) {
      _remaining -= const Duration(seconds: 1);
    } else {
      _advancePhase();
    }
    notifyListeners();
  }

  void _advancePhase() {
    if (_phase == FocusPhase.focus) {
      _completedSessions++;
      _phase = _completedSessions % 4 == 0
          ? FocusPhase.longBreak
          : FocusPhase.shortBreak;
    } else {
      _phase = FocusPhase.focus;
    }
    _remaining = phaseTotal;
  }

  /// Skip to the next phase immediately.
  void skipPhase() {
    _advancePhase();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
