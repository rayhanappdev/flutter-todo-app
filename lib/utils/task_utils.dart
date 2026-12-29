import '../models/app_settings.dart';
import '../models/task_item.dart';
import '../models/task_stats.dart';

/// Status filter used by the All-tasks screen.
enum StatusFilter {
  all,
  active,
  completed,
  starred,
  overdue;

  String get label => switch (this) {
        StatusFilter.all => 'All',
        StatusFilter.active => 'Active',
        StatusFilter.completed => 'Done',
        StatusFilter.starred => 'Starred',
        StatusFilter.overdue => 'Overdue',
      };
}

/// Pure filtering / sorting / grouping / stats logic (unit-tested).

bool taskMatchesQuery(TaskItem task, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return task.title.toLowerCase().contains(q) ||
      task.notes.toLowerCase().contains(q) ||
      task.category.toLowerCase().contains(q) ||
      task.tags.any((t) => t.toLowerCase().contains(q)) ||
      task.subtasks.any((s) => s.title.toLowerCase().contains(q));
}

List<TaskItem> filterTasks(
  Iterable<TaskItem> tasks, {
  String query = '',
  String? category,
  TaskPriority? priority,
  StatusFilter status = StatusFilter.all,
  String? tag,
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  return tasks.where((task) {
    if (task.trashed || task.archived) return false;
    if (!taskMatchesQuery(task, query)) return false;
    if (category != null && task.category != category) return false;
    if (priority != null && task.priority != priority) return false;
    if (tag != null && !task.tags.contains(tag)) return false;
    return switch (status) {
      StatusFilter.all => true,
      StatusFilter.active => !task.completed,
      StatusFilter.completed => task.completed,
      StatusFilter.starred => task.starred,
      StatusFilter.overdue => task.isOverdue(at),
    };
  }).toList();
}

List<TaskItem> sortTasks(Iterable<TaskItem> tasks, TaskSort sort) {
  final list = tasks.toList();
  int byTitle(TaskItem a, TaskItem b) =>
      a.title.toLowerCase().compareTo(b.title.toLowerCase());
  list.sort((a, b) {
    // Completed tasks always sink below active ones.
    if (a.completed != b.completed) return a.completed ? 1 : -1;
    return switch (sort) {
      TaskSort.dueDate => _compareDue(a, b, byTitle),
      TaskSort.priority => b.priority.weight != a.priority.weight
          ? b.priority.weight.compareTo(a.priority.weight)
          : _compareDue(a, b, byTitle),
      TaskSort.created => b.createdAt.compareTo(a.createdAt),
      TaskSort.title => byTitle(a, b),
    };
  });
  return list;
}

int _compareDue(TaskItem a, TaskItem b, int Function(TaskItem, TaskItem) tie) {
  if (a.dueAt == null && b.dueAt == null) return tie(a, b);
  if (a.dueAt == null) return 1; // no due date goes last
  if (b.dueAt == null) return -1;
  final cmp = a.dueAt!.compareTo(b.dueAt!);
  return cmp != 0 ? cmp : tie(a, b);
}

/// Tasks due today plus overdue active tasks (the Today view).
List<TaskItem> todayTasks(Iterable<TaskItem> tasks, DateTime now) {
  return tasks
      .where((t) =>
          !t.trashed &&
          !t.archived &&
          (t.isDueOn(now) || t.isOverdue(now)))
      .toList();
}

/// Active tasks due after today, grouped by calendar day, soonest first.
/// Tasks without a due date land under a `null` key at the end.
Map<DateTime?, List<TaskItem>> groupUpcoming(
  Iterable<TaskItem> tasks,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final groups = <DateTime?, List<TaskItem>>{};
  final upcoming = tasks.where((t) {
    if (t.trashed || t.archived || t.completed) return false;
    if (t.dueAt == null) return true;
    final day = DateTime(t.dueAt!.year, t.dueAt!.month, t.dueAt!.day);
    return day.isAfter(today);
  }).toList()
    ..sort((a, b) => _compareDue(a, b, (x, y) => x.title.compareTo(y.title)));
  for (final task in upcoming) {
    final key = task.dueAt == null
        ? null
        : DateTime(task.dueAt!.year, task.dueAt!.month, task.dueAt!.day);
    groups.putIfAbsent(key, () => []).add(task);
  }
  return groups;
}

/// The 7 days of the week containing [day], starting Monday.
List<DateTime> weekDays(DateTime day) {
  final monday = DateTime(day.year, day.month, day.day)
      .subtract(Duration(days: day.weekday - 1));
  return List.generate(7, (i) => monday.add(Duration(days: i)));
}

List<String> parseTags(String input) {
  final seen = <String>{};
  final tags = <String>[];
  for (final part in input.split(RegExp(r'[,\s]+'))) {
    final tag = part.trim().replaceFirst(RegExp(r'^#'), '').toLowerCase();
    if (tag.isNotEmpty && seen.add(tag)) tags.add(tag);
  }
  return tags;
}

TaskStats computeStats(Iterable<TaskItem> allTasks, DateTime now) {
  final tasks = allTasks.where((t) => !t.trashed && !t.archived).toList();
  final byCategory = <String, int>{};
  final byPriority = <TaskPriority, int>{
    for (final p in TaskPriority.values) p: 0,
  };
  for (final task in tasks) {
    byCategory[task.category] = (byCategory[task.category] ?? 0) + 1;
    byPriority[task.priority] = (byPriority[task.priority] ?? 0) + 1;
  }

  final today = DateTime(now.year, now.month, now.day);
  final last7 = List<int>.filled(7, 0);
  final completionDays = <DateTime>{};
  for (final task in tasks) {
    final doneAt = task.completedAt;
    if (!task.completed || doneAt == null) continue;
    final day = DateTime(doneAt.year, doneAt.month, doneAt.day);
    completionDays.add(day);
    final diff = today.difference(day).inDays;
    if (diff >= 0 && diff < 7) last7[6 - diff]++;
  }

  var streak = 0;
  var cursor = completionDays.contains(today)
      ? today
      : today.subtract(const Duration(days: 1));
  while (completionDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return TaskStats(
    total: tasks.length,
    active: tasks.where((t) => !t.completed).length,
    completed: tasks.where((t) => t.completed).length,
    overdue: tasks.where((t) => t.isOverdue(now)).length,
    dueToday: tasks.where((t) => t.isDueOn(now) && !t.completed).length,
    starred: tasks.where((t) => t.starred).length,
    byCategory: byCategory,
    byPriority: byPriority,
    completedLast7Days: last7,
    streakDays: streak,
  );
}
