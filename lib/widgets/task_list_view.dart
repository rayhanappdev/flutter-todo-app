import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../providers/focus_provider.dart';
import '../providers/tasks_provider.dart';
import '../screens/editor_screen.dart';
import '../screens/focus_screen.dart';
import 'task_card.dart';

/// Shared swipeable task list.
/// Swipe right = complete/reopen, swipe left = trash (with undo).
/// Long-press = full action menu.
class TaskListView extends StatelessWidget {
  const TaskListView({super.key, required this.tasks, this.shrinkWrap = false});

  final List<TaskItem> tasks;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TasksProvider>();
    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: shrinkWrap ? EdgeInsets.zero : const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Dismissible(
          key: ValueKey(task.id),
          background: _swipeBackground(
            context,
            color: Colors.green,
            icon: task.completed ? Icons.undo : Icons.check,
            alignment: Alignment.centerLeft,
          ),
          secondaryBackground: _swipeBackground(
            context,
            color: Colors.red,
            icon: Icons.delete_outline,
            alignment: Alignment.centerRight,
          ),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              provider.toggleCompleted(task.id);
              return false;
            }
            provider.trash(task.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Moved “${task.title}” to trash'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () => provider.restore(task.id),
                ),
              ),
            );
            return true;
          },
          child: TaskCard(
            task: task,
            onToggleCompleted: () => provider.toggleCompleted(task.id),
            onToggleStarred: () => provider.toggleStarred(task.id),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => EditorScreen(taskId: task.id)),
            ),
            onLongPress: () => _showActions(context, task),
          ),
        );
      },
    );
  }

  Widget _swipeBackground(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required Alignment alignment,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: alignment,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: Colors.white),
    );
  }

  void _showActions(BuildContext context, TaskItem task) {
    final provider = context.read<TasksProvider>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(task.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(task.category),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => EditorScreen(taskId: task.id)));
              },
            ),
            ListTile(
              leading: Icon(task.completed ? Icons.undo : Icons.check_circle_outline),
              title: Text(task.completed ? 'Mark as active' : 'Mark as done'),
              onTap: () {
                provider.toggleCompleted(task.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: const Text('Focus on this task'),
              onTap: () {
                context.read<FocusProvider>().attachTask(task.title);
                Navigator.pop(sheetContext);
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FocusScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Duplicate'),
              onTap: () {
                provider.duplicate(task.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: const Text('Archive'),
              onTap: () {
                provider.archive(task.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Move to trash',
                  style: TextStyle(color: Colors.red)),
              onTap: () {
                provider.trash(task.id);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}
