import '../models/task_item.dart';
import '../utils/formatters.dart';

/// Exports tasks as Markdown / plain text for copy-paste sharing.
class ExportService {
  ExportService._();

  static String toMarkdown(List<TaskItem> tasks, {DateTime? generatedAt}) {
    final buffer = StringBuffer()
      ..writeln('# KajBD tasks')
      ..writeln()
      ..writeln('Exported ${Formatters.date(generatedAt ?? DateTime.now())}')
      ..writeln();
    final visible = tasks.where((t) => !t.trashed).toList()
      ..sort((a, b) => a.category.compareTo(b.category));
    String? currentCategory;
    for (final task in visible) {
      if (task.category != currentCategory) {
        currentCategory = task.category;
        buffer
          ..writeln('## $currentCategory')
          ..writeln();
      }
      final box = task.completed ? '[x]' : '[ ]';
      final star = task.starred ? ' ★' : '';
      buffer.writeln('- $box ${task.title}$star');
      buffer.writeln(
          '  - Priority: ${task.priority.label}'
          '${task.dueAt == null ? '' : ' · Due: ${Formatters.date(task.dueAt!)} ${Formatters.time(task.dueAt!)}'}');
      if (task.notes.trim().isNotEmpty) {
        buffer.writeln('  - ${task.notes.trim()}');
      }
      for (final sub in task.subtasks) {
        buffer.writeln('  - ${sub.done ? '[x]' : '[ ]'} ${sub.title}');
      }
      if (task.tags.isNotEmpty) {
        buffer.writeln('  - Tags: ${task.tags.map((t) => '#$t').join(' ')}');
      }
    }
    return buffer.toString().trimRight();
  }

  static String toPlainText(List<TaskItem> tasks) {
    return tasks
        .where((t) => !t.trashed)
        .map((t) => '${t.completed ? '✓' : '○'} ${t.title} (${t.category})')
        .join('\n');
  }
}
