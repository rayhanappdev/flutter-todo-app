import 'task_item.dart';

/// How task lists are ordered.
enum TaskSort {
  dueDate,
  priority,
  created,
  title;

  String get label => switch (this) {
        TaskSort.dueDate => 'Due date',
        TaskSort.priority => 'Priority',
        TaskSort.created => 'Recently created',
        TaskSort.title => 'Title A–Z',
      };

  static TaskSort fromName(String? name) => TaskSort.values.firstWhere(
        (s) => s.name == name,
        orElse: () => TaskSort.dueDate,
      );
}

/// Persisted user preferences.
class AppSettings {
  const AppSettings({
    this.themeModeIndex = 0, // 0 system, 1 light, 2 dark
    this.sort = TaskSort.dueDate,
    this.defaultCategory = 'Personal',
    this.defaultPriority = TaskPriority.medium,
    this.showCompleted = true,
  });

  final int themeModeIndex;
  final TaskSort sort;
  final String defaultCategory;
  final TaskPriority defaultPriority;
  final bool showCompleted;

  AppSettings copyWith({
    int? themeModeIndex,
    TaskSort? sort,
    String? defaultCategory,
    TaskPriority? defaultPriority,
    bool? showCompleted,
  }) {
    return AppSettings(
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      sort: sort ?? this.sort,
      defaultCategory: defaultCategory ?? this.defaultCategory,
      defaultPriority: defaultPriority ?? this.defaultPriority,
      showCompleted: showCompleted ?? this.showCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeModeIndex': themeModeIndex,
        'sort': sort.name,
        'defaultCategory': defaultCategory,
        'defaultPriority': defaultPriority.name,
        'showCompleted': showCompleted,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeModeIndex: json['themeModeIndex'] as int? ?? 0,
        sort: TaskSort.fromName(json['sort'] as String?),
        defaultCategory: json['defaultCategory'] as String? ?? 'Personal',
        defaultPriority:
            TaskPriority.fromName(json['defaultPriority'] as String?),
        showCompleted: json['showCompleted'] as bool? ?? true,
      );
}
