import 'task_item.dart';

/// Aggregated numbers for the Insights screen. Built by
/// `computeStats` in utils/task_utils.dart.
class TaskStats {
  const TaskStats({
    required this.total,
    required this.active,
    required this.completed,
    required this.overdue,
    required this.dueToday,
    required this.starred,
    required this.byCategory,
    required this.byPriority,
    required this.completedLast7Days,
    required this.streakDays,
  });

  final int total;
  final int active;
  final int completed;
  final int overdue;
  final int dueToday;
  final int starred;
  final Map<String, int> byCategory;
  final Map<TaskPriority, int> byPriority;

  /// Completions per day for the last 7 days, oldest first.
  final List<int> completedLast7Days;

  /// Consecutive days (ending today or yesterday) with ≥1 completion.
  final int streakDays;

  double get completionRate => total == 0 ? 0 : completed / total;
}
