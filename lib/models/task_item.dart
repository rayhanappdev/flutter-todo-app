/// Priority of a task, ordered from least to most urgent.
enum TaskPriority {
  low,
  medium,
  high,
  urgent;

  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
        TaskPriority.urgent => 'Urgent',
      };

  /// Higher means more urgent; used for sorting.
  int get weight => index;

  static TaskPriority fromName(String? name) => TaskPriority.values.firstWhere(
        (p) => p.name == name,
        orElse: () => TaskPriority.medium,
      );
}

/// One checklist step inside a task.
class Subtask {
  const Subtask({required this.id, required this.title, this.done = false});

  final String id;
  final String title;
  final bool done;

  Subtask copyWith({String? title, bool? done}) =>
      Subtask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory Subtask.fromJson(Map<String, dynamic> json) => Subtask(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        done: json['done'] as bool? ?? false,
      );
}

/// A single to-do task. Immutable; mutate via [copyWith].
class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.notes = '',
    this.category = 'Personal',
    this.priority = TaskPriority.medium,
    this.dueAt,
    this.subtasks = const [],
    this.tags = const [],
    this.starred = false,
    this.completed = false,
    this.completedAt,
    this.archived = false,
    this.trashed = false,
    required this.createdAt,
    required this.updatedAt,
    this.isSample = false,
  });

  final String id;
  final String title;
  final String notes;
  final String category;
  final TaskPriority priority;
  final DateTime? dueAt;
  final List<Subtask> subtasks;
  final List<String> tags;
  final bool starred;
  final bool completed;
  final DateTime? completedAt;
  final bool archived;
  final bool trashed;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// True for the labelled first-launch sample tasks.
  final bool isSample;

  bool get isActive => !completed && !archived && !trashed;

  double get subtaskProgress {
    if (subtasks.isEmpty) return completed ? 1 : 0;
    return subtasks.where((s) => s.done).length / subtasks.length;
  }

  bool isOverdue(DateTime now) =>
      isActive && dueAt != null && dueAt!.isBefore(now);

  bool isDueOn(DateTime day) {
    final due = dueAt;
    if (due == null) return false;
    return due.year == day.year && due.month == day.month && due.day == day.day;
  }

  bool get matchesSearchHint => title.isNotEmpty;

  TaskItem copyWith({
    String? title,
    String? notes,
    String? category,
    TaskPriority? priority,
    DateTime? dueAt,
    bool clearDueAt = false,
    List<Subtask>? subtasks,
    List<String>? tags,
    bool? starred,
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    bool? archived,
    bool? trashed,
    DateTime? updatedAt,
    bool? isSample,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      subtasks: subtasks ?? this.subtasks,
      tags: tags ?? this.tags,
      starred: starred ?? this.starred,
      completed: completed ?? this.completed,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
      archived: archived ?? this.archived,
      trashed: trashed ?? this.trashed,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSample: isSample ?? this.isSample,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'category': category,
        'priority': priority.name,
        'dueAt': dueAt?.toIso8601String(),
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'tags': tags,
        'starred': starred,
        'completed': completed,
        'completedAt': completedAt?.toIso8601String(),
        'archived': archived,
        'trashed': trashed,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isSample': isSample,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    final created = parseDate(json['createdAt']) ?? DateTime.now();
    return TaskItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      category: json['category'] as String? ?? 'Personal',
      priority: TaskPriority.fromName(json['priority'] as String?),
      dueAt: parseDate(json['dueAt']),
      subtasks: (json['subtasks'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Subtask.fromJson)
          .toList(),
      tags: (json['tags'] as List? ?? const []).whereType<String>().toList(),
      starred: json['starred'] as bool? ?? false,
      completed: json['completed'] as bool? ?? false,
      completedAt: parseDate(json['completedAt']),
      archived: json['archived'] as bool? ?? false,
      trashed: json['trashed'] as bool? ?? false,
      createdAt: created,
      updatedAt: parseDate(json['updatedAt']) ?? created,
      isSample: json['isSample'] as bool? ?? false,
    );
  }
}
