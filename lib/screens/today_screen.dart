import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/tasks_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/task_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/task_list_view.dart';

/// Today: overdue + due-today tasks with a small progress summary.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final now = DateTime.now();
    if (!provider.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    var tasks = sortTasks(todayTasks(provider.tasks, now), settings.sort);
    if (!settings.showCompleted) {
      tasks = tasks.where((t) => !t.completed).toList();
    }
    final stats = provider.stats(now: now);
    final doneToday = tasks.where((t) => t.completed).length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${Formatters.greeting(now)} 👋',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          Formatters.date(now),
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.today,
                value: '${stats.dueToday}',
                label: 'Due today',
                color: AppColors.seed,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                icon: Icons.warning_amber,
                value: '${stats.overdue}',
                label: 'Overdue',
                color: AppColors.danger,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                icon: Icons.check_circle_outline,
                value: '$doneToday',
                label: 'Done today',
                color: AppColors.success,
              ),
            ),
          ],
        ),
        SectionHeader(title: "Today's tasks", count: tasks.length),
        if (tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: EmptyState(
              icon: Icons.celebration_outlined,
              title: 'All clear for today',
              message: 'Nothing due today. Tap + to plan something new.',
            ),
          )
        else
          TaskListView(tasks: tasks, shrinkWrap: true),
      ],
    );
  }
}
