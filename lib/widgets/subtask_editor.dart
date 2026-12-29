import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';

/// Editable subtask checklist used by the editor screen.
class SubtaskEditor extends StatefulWidget {
  const SubtaskEditor({
    super.key,
    required this.subtasks,
    required this.onChanged,
  });

  final List<Subtask> subtasks;
  final ValueChanged<List<Subtask>> onChanged;

  @override
  State<SubtaskEditor> createState() => _SubtaskEditorState();
}

class _SubtaskEditorState extends State<SubtaskEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
    widget.onChanged([
      ...widget.subtasks,
      Subtask(
        id: 's${DateTime.now().microsecondsSinceEpoch}',
        title: title,
      ),
    ]);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final subtask in widget.subtasks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Checkbox(
              value: subtask.done,
              onChanged: (value) => widget.onChanged([
                for (final s in widget.subtasks)
                  s.id == subtask.id ? s.copyWith(done: value ?? false) : s,
              ]),
            ),
            title: Text(
              subtask.title,
              style: TextStyle(
                decoration:
                    subtask.done ? TextDecoration.lineThrough : null,
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => widget.onChanged(
                  widget.subtasks.where((s) => s.id != subtask.id).toList()),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(),
                decoration: const InputDecoration(
                  hintText: 'Add a subtask…',
                  prefixIcon: Icon(Icons.add_task),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(onPressed: _add, child: const Text('Add')),
          ],
        ),
      ],
    );
  }
}
