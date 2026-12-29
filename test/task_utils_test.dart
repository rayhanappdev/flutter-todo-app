import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/models/app_settings.dart';
import 'package:flutter_todo_app/models/task_item.dart';
import 'package:flutter_todo_app/utils/task_utils.dart';

final _now = DateTime(2026, 12, 29, 12);

TaskItem task(
  String id,
  String title, {
  String category = 'Personal',
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueAt,
  bool completed = false,
  bool starred = false,
  bool trashed = false,
  List<String> tags = const [],
  DateTime? createdAt,
  DateTime? completedAt,
}) {
  return TaskItem(
    id: id,
    title: title,
    category: category,
    priority: priority,
    dueAt: dueAt,
    completed: completed,
    completedAt: completedAt,
    starred: starred,
    trashed: trashed,
    tags: tags,
    createdAt: createdAt ?? _now,
    updatedAt: _now,
  );
}

void main() {
  final tasks = [
    task('1', 'Buy milk', category: 'Personal', tags: ['home']),
    task('2', 'Ship release',
        category: 'Work',
        priority: TaskPriority.urgent,
        dueAt: DateTime(2026, 12, 29, 9),
        starred: true),
    task('3', 'Read book',
        category: 'Study', dueAt: DateTime(2027, 1, 2), completed: true),
    task('4', 'Old task', trashed: true),
  ];

  group('filterTasks', () {
    test('excludes trashed and archived', () {
      expect(filterTasks(tasks, now: _now).length, 3);
    });

    test('search matches title, category and tags', () {
      expect(filterTasks(tasks, query: 'milk').single.id, '1');
      expect(filterTasks(tasks, query: 'work').single.id, '2');
      expect(filterTasks(tasks, query: 'HOME').single.id, '1');
      expect(filterTasks(tasks, query: 'zzz'), isEmpty);
    });

    test('category and priority filters combine', () {
      final result = filterTasks(tasks,
          category: 'Work', priority: TaskPriority.urgent);
      expect(result.single.id, '2');
      expect(filterTasks(tasks, category: 'Work',
          priority: TaskPriority.low), isEmpty);
    });

    test('status filters', () {
      expect(
          filterTasks(tasks, status: StatusFilter.completed).single.id, '3');
      expect(filterTasks(tasks, status: StatusFilter.starred).single.id, '2');
      expect(
          filterTasks(tasks, status: StatusFilter.overdue, now: _now)
              .single
              .id,
          '2');
      expect(filterTasks(tasks, status: StatusFilter.active).length, 2);
    });

    test('tag filter', () {
      expect(filterTasks(tasks, tag: 'home').single.id, '1');
      expect(filterTasks(tasks, tag: 'nope'), isEmpty);
    });
  });

  group('sortTasks', () {
    test('due date sort puts earliest first, no-date last, done at bottom',
        () {
      final sorted = sortTasks(tasks.where((t) => !t.trashed), TaskSort.dueDate);
      expect(sorted.map((t) => t.id).toList(), ['2', '1', '3']);
    });

    test('priority sort puts urgent first', () {
      final sorted = sortTasks(
        [
          task('a', 'Low', priority: TaskPriority.low),
          task('b', 'Urgent', priority: TaskPriority.urgent),
          task('c', 'High', priority: TaskPriority.high),
        ],
        TaskSort.priority,
      );
      expect(sorted.map((t) => t.id).toList(), ['b', 'c', 'a']);
    });

    test('title sort is alphabetical and case-insensitive', () {
      final sorted = sortTasks(
        [task('a', 'banana'), task('b', 'Apple'), task('c', 'cherry')],
        TaskSort.title,
      );
      expect(sorted.map((t) => t.id).toList(), ['b', 'a', 'c']);
    });

    test('created sort is newest first', () {
      final sorted = sortTasks(
        [
          task('a', 'Old', createdAt: DateTime(2026, 1, 1)),
          task('b', 'New', createdAt: DateTime(2026, 12, 1)),
        ],
        TaskSort.created,
      );
      expect(sorted.first.id, 'b');
    });
  });

  group('today / upcoming / week', () {
    test('todayTasks includes due-today and overdue only', () {
      final result = todayTasks(tasks, _now);
      expect(result.map((t) => t.id).toList(), ['2']);
    });

    test('groupUpcoming groups by day with no-date last', () {
      final groups = groupUpcoming(
        [
          task('a', 'Later', dueAt: DateTime(2027, 1, 5, 10)),
          task('b', 'Soon', dueAt: DateTime(2026, 12, 31, 9)),
          task('c', 'Also soon', dueAt: DateTime(2026, 12, 31, 18)),
          task('d', 'Someday'),
          task('e', 'Today', dueAt: DateTime(2026, 12, 29, 20)),
          task('f', 'Done future',
              dueAt: DateTime(2027, 1, 3), completed: true),
        ],
        _now,
      );
      expect(groups.keys.toList(),
          [DateTime(2026, 12, 31), DateTime(2027, 1, 5), null]);
      expect(groups[DateTime(2026, 12, 31)]!.length, 2);
    });

    test('weekDays starts on Monday', () {
      // 2026-12-29 is a Tuesday.
      final days = weekDays(DateTime(2026, 12, 29));
      expect(days.length, 7);
      expect(days.first, DateTime(2026, 12, 28));
      expect(days.first.weekday, DateTime.monday);
      expect(days.last, DateTime(2027, 1, 3));
    });
  });

  group('parseTags', () {
    test('splits, strips #, lowercases and dedupes', () {
      expect(parseTags('Work, #urgent  work,, client'),
          ['work', 'urgent', 'client']);
      expect(parseTags(''), isEmpty);
    });
  });

  group('computeStats', () {
    test('counts, breakdowns, last-7-days and streak', () {
      final stats = computeStats(
        [
          task('1', 'A', category: 'Work'),
          task('2', 'B',
              category: 'Work',
              priority: TaskPriority.high,
              completed: true,
              completedAt: DateTime(2026, 12, 29, 9)),
          task('3', 'C',
              category: 'Study',
              completed: true,
              completedAt: DateTime(2026, 12, 28, 9)),
          task('4', 'D',
              dueAt: DateTime(2026, 12, 20), starred: true),
          task('5', 'E', trashed: true),
        ],
        _now,
      );
      expect(stats.total, 4);
      expect(stats.active, 2);
      expect(stats.completed, 2);
      expect(stats.overdue, 1);
      expect(stats.starred, 1);
      expect(stats.completionRate, 0.5);
      expect(stats.byCategory['Work'], 2);
      expect(stats.byPriority[TaskPriority.high], 1);
      expect(stats.completedLast7Days.last, 1);
      expect(stats.completedLast7Days[5], 1);
      expect(stats.streakDays, 2);
    });

    test('empty stats are zero', () {
      final stats = computeStats(const [], _now);
      expect(stats.total, 0);
      expect(stats.completionRate, 0);
      expect(stats.streakDays, 0);
    });
  });
}
