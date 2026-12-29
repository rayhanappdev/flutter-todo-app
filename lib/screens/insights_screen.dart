import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/tasks_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Insights: completion ring, streak, last-7-days bar chart and
/// per-category / per-priority breakdown bars.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    if (!provider.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    final now = DateTime.now();
    final stats = provider.stats(now: now);
    final maxDay = stats.completedLast7Days.fold(1, (a, b) => a > b ? a : b);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                ProgressRing(
                  progress: stats.completionRate,
                  size: 120,
                  strokeWidth: 11,
                  child: Text(
                    '${(stats.completionRate * 100).round()}%',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Completion rate',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        '${stats.completed} of ${stats.total} tasks done',
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department,
                              color: AppColors.accent),
                          const SizedBox(width: 4),
                          Text(
                            '${stats.streakDays} day streak',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            StatCard(
                icon: Icons.pending_actions,
                value: '${stats.active}',
                label: 'Active',
                color: AppColors.seed),
            StatCard(
                icon: Icons.check_circle_outline,
                value: '${stats.completed}',
                label: 'Completed',
                color: AppColors.success),
            StatCard(
                icon: Icons.warning_amber,
                value: '${stats.overdue}',
                label: 'Overdue',
                color: AppColors.danger),
            StatCard(
                icon: Icons.star_outline,
                value: '${stats.starred}',
                label: 'Starred',
                color: AppColors.accent),
          ],
        ),
        const SectionHeader(title: 'Completed — last 7 days'),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      children: [
                        Text('${stats.completedLast7Days[i]}',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          height: 14 + 86 * stats.completedLast7Days[i] / maxDay,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: i == 6
                                ? AppColors.accent
                                : AppColors.seed.withValues(alpha: .75),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          Formatters.dayName(
                              now.subtract(Duration(days: 6 - i))),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SectionHeader(title: 'By category'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (stats.byCategory.isEmpty)
                  const Text('No tasks yet')
                else
                  for (final entry in stats.byCategory.entries)
                    _BreakdownRow(
                      label: entry.key,
                      count: entry.value,
                      total: stats.total,
                      color: AppColors.category(entry.key),
                    ),
              ],
            ),
          ),
        ),
        const SectionHeader(title: 'By priority'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                for (final entry in stats.byPriority.entries)
                  _BreakdownRow(
                    label: entry.key.label,
                    count: entry.value,
                    total: stats.total,
                    color: AppColors.priority(entry.key),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 86, child: Text(label)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : count / total,
                minHeight: 10,
                color: color,
                backgroundColor: color.withValues(alpha: .15),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
