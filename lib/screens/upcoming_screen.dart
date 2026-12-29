import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/tasks_provider.dart';
import '../utils/formatters.dart';
import '../utils/task_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/task_list_view.dart';

/// Upcoming active tasks grouped by due date.
class UpcomingScreen extends StatelessWidget {
  const UpcomingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    if (!provider.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = DateTime.now();
    final groups = groupUpcoming(provider.tasks, now);
    if (groups.isEmpty) {
      return const EmptyState(
        icon: Icons.event_available_outlined,
        title: 'Nothing upcoming',
        message: 'Future tasks will appear here, grouped by date.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final entry in groups.entries) ...[
          SectionHeader(
            title: entry.key == null
                ? 'No due date'
                : '${Formatters.dayName(entry.key!)} · ${Formatters.date(entry.key!)}',
            count: entry.value.length,
          ),
          TaskListView(tasks: entry.value, shrinkWrap: true),
        ],
      ],
    );
  }
}
