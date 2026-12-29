import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/task_item.dart';
import '../models/task_stats.dart';
import '../services/seed_data.dart';
import '../services/storage_service.dart';
import '../utils/task_utils.dart';

/// Owns all tasks + categories and persists every mutation.
class TasksProvider extends ChangeNotifier {
  TasksProvider(this._storage);

  final StorageService _storage;
  List<TaskItem> _tasks = [];
  List<String> _categories = [];
  bool _loaded = false;
  int _seq = 0;

  bool get loaded => _loaded;
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  List<String> get categories => List.unmodifiable(_categories);

  List<TaskItem> get visible =>
      _tasks.where((t) => !t.trashed && !t.archived).toList();
  List<TaskItem> get archived =>
      _tasks.where((t) => t.archived && !t.trashed).toList();
  List<TaskItem> get trashed => _tasks.where((t) => t.trashed).toList();

  List<String> get allTags {
    final tags = <String>{};
    for (final task in visible) {
      tags.addAll(task.tags);
    }
    return tags.toList()..sort();
  }

  TaskItem? byId(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  String _newId() =>
      't${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  Future<void> load() async {
    final storedTasks = await _storage.loadTasks();
    final storedCategories = await _storage.loadCategories();
    if (storedTasks == null) {
      _tasks = SeedData.tasks(DateTime.now());
      _categories = SeedData.categories();
      await _persist();
      await _storage.saveCategories(_categories);
    } else {
      _tasks = storedTasks;
      _categories = (storedCategories == null || storedCategories.isEmpty)
          ? SeedData.categories()
          : storedCategories;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() => _storage.saveTasks(_tasks);

  void _replace(TaskItem updated) {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index < 0) return;
    _tasks[index] = updated.copyWith(updatedAt: DateTime.now());
    notifyListeners();
    _persist();
  }

  TaskItem addTask({
    required String title,
    String notes = '',
    String category = 'Personal',
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueAt,
    List<Subtask> subtasks = const [],
    List<String> tags = const [],
    bool starred = false,
  }) {
    final now = DateTime.now();
    final task = TaskItem(
      id: _newId(),
      title: title.trim(),
      notes: notes.trim(),
      category: category,
      priority: priority,
      dueAt: dueAt,
      subtasks: subtasks,
      tags: tags,
      starred: starred,
      createdAt: now,
      updatedAt: now,
    );
    _tasks = [task, ..._tasks];
    if (!_categories.contains(category)) {
      _categories = [..._categories, category];
      _storage.saveCategories(_categories);
    }
    notifyListeners();
    _persist();
    return task;
  }

  void updateTask(TaskItem task) => _replace(task);

  void toggleCompleted(String id) {
    final task = byId(id);
    if (task == null) return;
    final now = DateTime.now();
    _replace(task.completed
        ? task.copyWith(completed: false, clearCompletedAt: true)
        : task.copyWith(completed: true, completedAt: now));
  }

  void toggleStarred(String id) {
    final task = byId(id);
    if (task != null) _replace(task.copyWith(starred: !task.starred));
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final task = byId(taskId);
    if (task == null) return;
    _replace(task.copyWith(
      subtasks: task.subtasks
          .map((s) => s.id == subtaskId ? s.copyWith(done: !s.done) : s)
          .toList(),
    ));
  }

  void archive(String id) {
    final task = byId(id);
    if (task != null) _replace(task.copyWith(archived: true));
  }

  void unarchive(String id) {
    final task = byId(id);
    if (task != null) _replace(task.copyWith(archived: false));
  }

  /// Soft delete: moves to trash.
  void trash(String id) {
    final task = byId(id);
    if (task != null) _replace(task.copyWith(trashed: true, archived: false));
  }

  void restore(String id) {
    final task = byId(id);
    if (task != null) _replace(task.copyWith(trashed: false));
  }

  void deleteForever(String id) {
    _tasks = _tasks.where((t) => t.id != id).toList();
    notifyListeners();
    _persist();
  }

  void emptyTrash() {
    _tasks = _tasks.where((t) => !t.trashed).toList();
    notifyListeners();
    _persist();
  }

  TaskItem? duplicate(String id) {
    final task = byId(id);
    if (task == null) return null;
    final now = DateTime.now();
    final copy = TaskItem(
      id: _newId(),
      title: '${task.title} (copy)',
      notes: task.notes,
      category: task.category,
      priority: task.priority,
      dueAt: task.dueAt,
      subtasks: task.subtasks
          .map((s) => Subtask(id: _newId(), title: s.title))
          .toList(),
      tags: [...task.tags],
      starred: task.starred,
      createdAt: now,
      updatedAt: now,
    );
    _tasks = [copy, ..._tasks];
    notifyListeners();
    _persist();
    return copy;
  }

  bool addCategory(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || _categories.contains(trimmed)) return false;
    _categories = [..._categories, trimmed];
    notifyListeners();
    _storage.saveCategories(_categories);
    return true;
  }

  /// Removes a category; its tasks move to Personal.
  void removeCategory(String name) {
    _categories = _categories.where((c) => c != name).toList();
    _tasks = _tasks
        .map((t) => t.category == name ? t.copyWith(category: 'Personal') : t)
        .toList();
    if (!_categories.contains('Personal')) {
      _categories = ['Personal', ..._categories];
    }
    notifyListeners();
    _storage.saveCategories(_categories);
    _persist();
  }

  List<TaskItem> query({
    String search = '',
    String? category,
    TaskPriority? priority,
    StatusFilter status = StatusFilter.all,
    String? tag,
    TaskSort sort = TaskSort.dueDate,
  }) {
    return sortTasks(
      filterTasks(_tasks,
          query: search,
          category: category,
          priority: priority,
          status: status,
          tag: tag),
      sort,
    );
  }

  TaskStats stats({DateTime? now}) => computeStats(_tasks, now ?? DateTime.now());
}
