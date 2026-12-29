import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../providers/tasks_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';

/// Archived and trashed tasks with restore / permanent delete.
class ArchiveTrashScreen extends StatelessWidget {
  const ArchiveTrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Archive & trash')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeader(title: 'Archived', count: provider.archived.length),
          if (provider.archived.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: EmptyState(
                icon: Icons.archive_outlined,
                title: 'Archive is empty',
                message: 'Archived tasks wait here, out of your way.',
              ),
            )
          else
            for (final task in provider.archived)
              _Row(
                task: task,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.unarchive_outlined),
                    tooltip: 'Restore',
                    onPressed: () => provider.unarchive(task.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Move to trash',
                    onPressed: () => provider.trash(task.id),
                  ),
                ],
              ),
          SectionHeader(
            title: 'Trash',
            count: provider.trashed.length,
            trailing: provider.trashed.isEmpty
                ? null
                : TextButton(
                    onPressed: () => _confirmEmptyTrash(context),
                    child: const Text('Empty trash'),
                  ),
          ),
          if (provider.trashed.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: EmptyState(
                icon: Icons.delete_outline,
                title: 'Trash is empty',
                message: 'Deleted tasks can be restored from here.',
              ),
            )
          else
            for (final task in provider.trashed)
              _Row(
                task: task,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.restore_from_trash_outlined),
                    tooltip: 'Restore',
                    onPressed: () => provider.restore(task.id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    tooltip: 'Delete forever',
                    onPressed: () => provider.deleteForever(task.id),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  Future<void> _confirmEmptyTrash(BuildContext context) async {
    final provider = context.read<TasksProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Empty trash?'),
        content: const Text('All trashed tasks will be permanently deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete all')),
        ],
      ),
    );
    if (confirmed == true) provider.emptyTrash();
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.task, required this.actions});

  final TaskItem task;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(task.completed
            ? Icons.check_circle_outline
            : Icons.radio_button_unchecked),
        title: Text(task.title),
        subtitle: Text(task.category),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: actions),
      ),
    );
  }
}
