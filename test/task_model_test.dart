import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/models/task_item.dart';

TaskItem makeTask({
  bool completed = false,
  DateTime? dueAt,
  List<Subtask> subtasks = const [],
}) {
  final now = DateTime(2026, 12, 29, 10);
  return TaskItem(
    id: 't1',
    title: 'Write report',
    notes: 'Q4 summary',
    category: 'Work',
    priority: TaskPriority.high,
    dueAt: dueAt,
    subtasks: subtasks,
    tags: const ['report', 'q4'],
    starred: true,
    completed: completed,
    completedAt: completed ? now : null,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('TaskItem serialization', () {
    test('round-trips through JSON', () {
      final task = makeTask(
        dueAt: DateTime(2026, 12, 30, 17),
        subtasks: const [Subtask(id: 's1', title: 'Draft', done: true)],
      );
      final restored = TaskItem.fromJson(task.toJson());
      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.notes, task.notes);
      expect(restored.category, 'Work');
      expect(restored.priority, TaskPriority.high);
      expect(restored.dueAt, task.dueAt);
      expect(restored.subtasks.single.done, isTrue);
      expect(restored.tags, ['report', 'q4']);
      expect(restored.starred, isTrue);
      expect(restored.createdAt, task.createdAt);
    });

    test('fromJson tolerates missing fields', () {
      final task = TaskItem.fromJson({'id': 'x', 'title': 'Hi'});
      expect(task.category, 'Personal');
      expect(task.priority, TaskPriority.medium);
      expect(task.dueAt, isNull);
      expect(task.subtasks, isEmpty);
      expect(task.completed, isFalse);
    });

    test('unknown priority name falls back to medium', () {
      expect(TaskPriority.fromName('nope'), TaskPriority.medium);
      expect(TaskPriority.fromName(null), TaskPriority.medium);
      expect(TaskPriority.fromName('urgent'), TaskPriority.urgent);
    });
  });

  group('TaskItem logic', () {
    test('subtask progress', () {
      final task = makeTask(subtasks: const [
        Subtask(id: 'a', title: 'A', done: true),
        Subtask(id: 'b', title: 'B'),
        Subtask(id: 'c', title: 'C', done: true),
        Subtask(id: 'd', title: 'D'),
      ]);
      expect(task.subtaskProgress, 0.5);
    });

    test('progress with no subtasks follows completion', () {
      expect(makeTask().subtaskProgress, 0);
      expect(makeTask(completed: true).subtaskProgress, 1);
    });

    test('overdue only for active past-due tasks', () {
      final now = DateTime(2026, 12, 29, 12);
      expect(makeTask(dueAt: DateTime(2026, 12, 29, 9)).isOverdue(now), isTrue);
      expect(makeTask(dueAt: DateTime(2026, 12, 30)).isOverdue(now), isFalse);
      expect(
        makeTask(completed: true, dueAt: DateTime(2026, 12, 1))
            .isOverdue(now),
        isFalse,
      );
      expect(makeTask().isOverdue(now), isFalse);
    });

    test('isDueOn matches calendar day', () {
      final task = makeTask(dueAt: DateTime(2026, 12, 29, 23, 59));
      expect(task.isDueOn(DateTime(2026, 12, 29)), isTrue);
      expect(task.isDueOn(DateTime(2026, 12, 30)), isFalse);
      expect(makeTask().isDueOn(DateTime(2026, 12, 29)), isFalse);
    });

    test('copyWith can clear due and completed timestamps', () {
      final task = makeTask(completed: true, dueAt: DateTime(2026, 12, 30));
      final cleared =
          task.copyWith(clearDueAt: true, clearCompletedAt: true);
      expect(cleared.dueAt, isNull);
      expect(cleared.completedAt, isNull);
      expect(cleared.title, task.title);
    });
  });
}
