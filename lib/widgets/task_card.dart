import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'priority_chip.dart';

/// One task row: complete toggle, title, meta chips, subtask progress,
/// star. Tap opens the editor; long-press opens the action menu
/// (handled by the parent list).
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleCompleted,
    required this.onToggleStarred,
    required this.onTap,
    this.onLongPress,
  });

  final TaskItem task;
  final VoidCallback onToggleCompleted;
  final VoidCallback onToggleStarred;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = task.isOverdue(now);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 10, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: task.completed,
                shape: const CircleBorder(),
                onChanged: (_) => onToggleCompleted(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: task.completed
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                      child: Text(task.title),
                    ),
                    if (task.notes.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        task.notes.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        CategoryChip(category: task.category),
                        PriorityChip(priority: task.priority),
                        if (task.dueAt != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.schedule,
                                  size: 14,
                                  color: overdue
                                      ? AppColors.danger
                                      : scheme.onSurfaceVariant),
                              const SizedBox(width: 3),
                              Text(
                                Formatters.dueLabel(task.dueAt!, now),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: overdue
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: overdue
                                      ? AppColors.danger
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        if (task.isSample)
                          const Text('Sample',
                              style: TextStyle(
                                  fontSize: 11, fontStyle: FontStyle.italic)),
                        for (final tag in task.tags.take(3))
                          Text('#$tag',
                              style: TextStyle(
                                  fontSize: 12, color: scheme.primary)),
                      ],
                    ),
                    if (task.subtasks.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: task.subtaskProgress,
                                minHeight: 6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${task.subtasks.where((s) => s.done).length}/${task.subtasks.length}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  task.starred ? Icons.star : Icons.star_border,
                  color: task.starred ? AppColors.accent : null,
                ),
                tooltip: task.starred ? 'Unstar' : 'Star',
                onPressed: onToggleStarred,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
