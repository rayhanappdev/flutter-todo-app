import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../models/task_item.dart';
import '../providers/settings_provider.dart';
import '../providers/tasks_provider.dart';
import '../utils/task_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_field.dart';
import '../widgets/task_list_view.dart';

/// All tasks with search + category/priority/status/tag filters and sorting.
class AllTasksScreen extends StatefulWidget {
  const AllTasksScreen({super.key});

  @override
  State<AllTasksScreen> createState() => _AllTasksScreenState();
}

class _AllTasksScreenState extends State<AllTasksScreen> {
  final _search = TextEditingController();
  String? _category;
  TaskPriority? _priority;
  StatusFilter _status = StatusFilter.all;
  String? _tag;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    final settings = context.watch<SettingsProvider>();
    if (!provider.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    final tasks = provider.query(
      search: _search.text,
      category: _category,
      priority: _priority,
      status: _status,
      tag: _tag,
      sort: settings.settings.sort,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: SearchField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<TaskSort>(
                icon: const Icon(Icons.sort),
                tooltip: 'Sort by',
                initialValue: settings.settings.sort,
                onSelected: settings.setSort,
                itemBuilder: (_) => [
                  for (final sort in TaskSort.values)
                    PopupMenuItem(value: sort, child: Text(sort.label)),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final status in StatusFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(status.label),
                    selected: _status == status,
                    onSelected: (_) => setState(() => _status = status),
                  ),
                ),
              for (final category in provider.categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (selected) =>
                        setState(() => _category = selected ? category : null),
                  ),
                ),
              for (final priority in TaskPriority.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: const Icon(Icons.flag, size: 14),
                    label: Text(priority.label),
                    selected: _priority == priority,
                    onSelected: (selected) =>
                        setState(() => _priority = selected ? priority : null),
                  ),
                ),
              for (final tag in provider.allTags)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('#$tag'),
                    selected: _tag == tag,
                    onSelected: (selected) =>
                        setState(() => _tag = selected ? tag : null),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  title: 'No tasks match',
                  message: 'Try a different search or clear the filters.',
                )
              : TaskListView(tasks: tasks),
        ),
      ],
    );
  }
}
