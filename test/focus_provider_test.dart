import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/providers/focus_provider.dart';

void main() {
  test('defaults to 25/5 focus phase, not running', () {
    final focus = FocusProvider();
    expect(focus.phase, FocusPhase.focus);
    expect(focus.remaining, const Duration(minutes: 25));
    expect(focus.running, isFalse);
    expect(focus.completedSessions, 0);
    expect(focus.progress, 0);
  });

  test('tick counts down one second', () {
    final focus = FocusProvider()..tick();
    expect(focus.remaining, const Duration(minutes: 24, seconds: 59));
    expect(focus.progress, greaterThan(0));
  });

  test('finishing focus starts a break and counts the session', () {
    final focus = FocusProvider();
    focus.skipPhase();
    expect(focus.phase, FocusPhase.shortBreak);
    expect(focus.remaining, const Duration(minutes: 5));
    expect(focus.completedSessions, 1);
    focus.skipPhase();
    expect(focus.phase, FocusPhase.focus);
    expect(focus.remaining, const Duration(minutes: 25));
  });

  test('fourth completed session earns a long break', () {
    final focus = FocusProvider();
    for (var i = 0; i < 4; i++) {
      focus.skipPhase(); // finish focus
      if (i < 3) focus.skipPhase(); // finish break
    }
    expect(focus.completedSessions, 4);
    expect(focus.phase, FocusPhase.longBreak);
    expect(focus.remaining, const Duration(minutes: 15));
  });

  test('preset change resets to focus with new durations', () {
    final focus = FocusProvider()
      ..skipPhase()
      ..setPreset(0);
    expect(focus.phase, FocusPhase.focus);
    expect(focus.remaining, const Duration(minutes: 15));
    focus.setPreset(2);
    expect(focus.remaining, const Duration(minutes: 50));
    focus.setPreset(99); // ignored
    expect(focus.remaining, const Duration(minutes: 50));
  });

  test('reset returns to a fresh focus phase', () {
    final focus = FocusProvider()
      ..tick()
      ..tick()
      ..reset();
    expect(focus.remaining, const Duration(minutes: 25));
    expect(focus.phase, FocusPhase.focus);
    expect(focus.running, isFalse);
  });

  test('attach and detach a task title', () {
    final focus = FocusProvider()..attachTask('Write report');
    expect(focus.taskTitle, 'Write report');
    focus.attachTask(null);
    expect(focus.taskTitle, isNull);
  });
}
