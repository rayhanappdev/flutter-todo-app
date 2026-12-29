import '../models/task_item.dart';
import '../utils/constants.dart';

/// Labelled sample tasks shown on first launch so every screen has
/// something real to display. Users can delete them like any task.
class SeedData {
  SeedData._();

  static List<String> categories() => [...AppConstants.defaultCategories];

  static List<TaskItem> tasks(DateTime now) {
    DateTime at(int dayOffset, int hour) =>
        DateTime(now.year, now.month, now.day + dayOffset, hour);
    var seq = 0;
    String id() => 'sample-${seq++}';
    TaskItem make({
      required String title,
      String notes = '',
      String category = 'Personal',
      TaskPriority priority = TaskPriority.medium,
      DateTime? dueAt,
      List<Subtask> subtasks = const [],
      List<String> tags = const [],
      bool starred = false,
      bool completed = false,
    }) {
      return TaskItem(
        id: id(),
        title: title,
        notes: notes,
        category: category,
        priority: priority,
        dueAt: dueAt,
        subtasks: subtasks,
        tags: tags,
        starred: starred,
        completed: completed,
        completedAt: completed ? now.subtract(const Duration(hours: 2)) : null,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
        isSample: true,
      );
    }

    return [
      make(
        title: 'Welcome to KajBD — tap + to add your first task',
        notes: 'Sample task. Swipe right to complete, swipe left to trash, '
            'long-press for more actions.',
        category: 'Personal',
        priority: TaskPriority.high,
        dueAt: at(0, 18),
        starred: true,
        tags: ['sample', 'getting-started'],
        subtasks: const [
          Subtask(id: 's1', title: 'Explore Today and Upcoming', done: true),
          Subtask(id: 's2', title: 'Try the Focus timer'),
          Subtask(id: 's3', title: 'Check Insights'),
        ],
      ),
      make(
        title: 'Prepare weekly work report',
        category: 'Work',
        priority: TaskPriority.urgent,
        dueAt: at(0, 17),
        tags: ['sample', 'report'],
      ),
      make(
        title: 'Revise Flutter state management notes',
        category: 'Study',
        priority: TaskPriority.medium,
        dueAt: at(1, 20),
        tags: ['sample', 'flutter'],
      ),
      make(
        title: 'Morning walk — 30 minutes',
        category: 'Health',
        priority: TaskPriority.low,
        dueAt: at(1, 7),
        tags: ['sample'],
        completed: true,
      ),
      make(
        title: 'Pay electricity bill',
        category: 'Finance',
        priority: TaskPriority.high,
        dueAt: at(3, 12),
        tags: ['sample', 'bill'],
      ),
      make(
        title: 'Plan weekend grocery list',
        category: 'Personal',
        dueAt: at(5, 10),
        tags: ['sample'],
      ),
    ];
  }
}
