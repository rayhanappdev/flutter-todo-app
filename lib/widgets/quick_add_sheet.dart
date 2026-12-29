import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../providers/settings_provider.dart';
import '../providers/tasks_provider.dart';
import '../utils/formatters.dart';

/// Fast task capture: title + category + priority + due shortcut.
Future<void> showQuickAdd(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _QuickAddSheet(),
  );
}

class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet();

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  final _title = TextEditingController();
  late String _category;
  late TaskPriority _priority;
  DateTime? _dueAt;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>().settings;
    _category = settings.defaultCategory;
    _priority = settings.defaultPriority;
    final now = DateTime.now();
    _dueAt = DateTime(now.year, now.month, now.day, 18);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    context.read<TasksProvider>().addTask(
          title: title,
          category: _category,
          priority: _priority,
          dueAt: _dueAt,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<TasksProvider>().categories;
    final now = DateTime.now();
    DateTime dayAt(int offset) =>
        DateTime(now.year, now.month, now.day + offset, 18);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New task',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              hintText: 'What needs to be done?',
              prefixIcon: Icon(Icons.task_alt),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (final category in categories)
                ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final priority in TaskPriority.values)
                ChoiceChip(
                  label: Text(priority.label),
                  selected: _priority == priority,
                  onSelected: (_) => setState(() => _priority = priority),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Today'),
                selected: _dueAt == dayAt(0),
                onSelected: (_) => setState(() => _dueAt = dayAt(0)),
              ),
              ChoiceChip(
                label: const Text('Tomorrow'),
                selected: _dueAt == dayAt(1),
                onSelected: (_) => setState(() => _dueAt = dayAt(1)),
              ),
              ChoiceChip(
                label: const Text('Next week'),
                selected: _dueAt == dayAt(7),
                onSelected: (_) => setState(() => _dueAt = dayAt(7)),
              ),
              ChoiceChip(
                label: const Text('No date'),
                selected: _dueAt == null,
                onSelected: (_) => setState(() => _dueAt = null),
              ),
            ],
          ),
          if (_dueAt != null) ...[
            const SizedBox(height: 8),
            Text('Due ${Formatters.dueLabel(_dueAt!, now)}',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.add),
              label: const Text('Add task'),
            ),
          ),
        ],
      ),
    );
  }
}
