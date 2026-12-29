import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../providers/settings_provider.dart';
import '../providers/tasks_provider.dart';
import '../utils/formatters.dart';
import '../utils/task_utils.dart';
import '../widgets/section_header.dart';
import '../widgets/subtask_editor.dart';

/// Full task editor: title, notes, category (incl. custom), priority,
/// due date + time, subtasks, tags, star, archive/trash/duplicate.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, this.taskId});

  /// Null creates a new task.
  final String? taskId;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _tags = TextEditingController();
  String _category = 'Personal';
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueAt;
  List<Subtask> _subtasks = [];
  bool _starred = false;
  bool _initialized = false;

  TaskItem? get _existing => widget.taskId == null
      ? null
      : context.read<TasksProvider>().byId(widget.taskId!);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final task = _existing;
    if (task != null) {
      _title.text = task.title;
      _notes.text = task.notes;
      _tags.text = task.tags.join(', ');
      _category = task.category;
      _priority = task.priority;
      _dueAt = task.dueAt;
      _subtasks = [...task.subtasks];
      _starred = task.starred;
    } else {
      final settings = context.read<SettingsProvider>().settings;
      _category = settings.defaultCategory;
      _priority = settings.defaultPriority;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _tags.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Give the task a title first')),
      );
      return;
    }
    final provider = context.read<TasksProvider>();
    final existing = _existing;
    if (existing == null) {
      provider.addTask(
        title: title,
        notes: _notes.text,
        category: _category,
        priority: _priority,
        dueAt: _dueAt,
        subtasks: _subtasks,
        tags: parseTags(_tags.text),
        starred: _starred,
      );
    } else {
      provider.updateTask(existing.copyWith(
        title: title,
        notes: _notes.text.trim(),
        category: _category,
        priority: _priority,
        dueAt: _dueAt,
        clearDueAt: _dueAt == null,
        subtasks: _subtasks,
        tags: parseTags(_tags.text),
        starred: _starred,
        isSample: false,
      ));
    }
    Navigator.pop(context);
  }

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt ?? now),
    );
    if (!mounted) return;
    setState(() {
      _dueAt = DateTime(date.year, date.month, date.day,
          time?.hour ?? 18, time?.minute ?? 0);
    });
  }

  Future<void> _addCategory() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Freelance'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, controller.text),
              child: const Text('Add')),
        ],
      ),
    );
    if (name == null || !mounted) return;
    if (context.read<TasksProvider>().addCategory(name)) {
      setState(() => _category = name.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<TasksProvider>().categories;
    final existing = _existing;
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'New task' : 'Edit task'),
        actions: [
          IconButton(
            icon: Icon(_starred ? Icons.star : Icons.star_border),
            color: _starred ? Colors.orange : null,
            onPressed: () => setState(() => _starred = !_starred),
          ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(hintText: 'Task title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Notes (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SectionHeader(title: 'Category'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in categories)
                ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Custom'),
                onPressed: _addCategory,
              ),
            ],
          ),
          const SectionHeader(title: 'Priority'),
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
          const SectionHeader(title: 'Due date & time'),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDue,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(_dueAt == null
                      ? 'Set due date'
                      : '${Formatters.date(_dueAt!)} · ${Formatters.time(_dueAt!)}'),
                ),
              ),
              if (_dueAt != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear due date',
                  onPressed: () => setState(() => _dueAt = null),
                ),
            ],
          ),
          const SectionHeader(title: 'Subtasks'),
          SubtaskEditor(
            subtasks: _subtasks,
            onChanged: (value) => setState(() => _subtasks = value),
          ),
          const SectionHeader(title: 'Tags'),
          TextField(
            controller: _tags,
            decoration: const InputDecoration(
              hintText: 'comma separated, e.g. urgent, client',
              prefixIcon: Icon(Icons.tag),
            ),
          ),
          if (existing != null) ...[
            const SizedBox(height: 28),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Duplicate'),
                  onPressed: () {
                    context.read<TasksProvider>().duplicate(existing.id);
                    Navigator.pop(context);
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.archive_outlined),
                  label: const Text('Archive'),
                  onPressed: () {
                    context.read<TasksProvider>().archive(existing.id);
                    Navigator.pop(context);
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text('Trash',
                      style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    context.read<TasksProvider>().trash(existing.id);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Created ${Formatters.date(existing.createdAt)}'
              '${existing.completedAt == null ? '' : ' · Completed ${Formatters.date(existing.completedAt!)}'}',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(existing == null ? 'Add task' : 'Save changes'),
          ),
        ],
      ),
    );
  }
}
