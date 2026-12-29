import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/focus_provider.dart';
import '../providers/tasks_provider.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/progress_ring.dart';

/// Pomodoro focus timer, optionally attached to an active task.
class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final focus = context.watch<FocusProvider>();
    final activeTasks = context
        .watch<TasksProvider>()
        .visible
        .where((t) => !t.completed)
        .toList();
    final phaseColor = focus.phase == FocusPhase.focus
        ? AppColors.seed
        : AppColors.success;
    return Scaffold(
      appBar: AppBar(title: const Text('Focus timer')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ProgressRing(
              progress: focus.progress,
              size: 250,
              strokeWidth: 16,
              color: phaseColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Formatters.duration(focus.remaining),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    focus.phaseLabel,
                    style: TextStyle(
                      color: phaseColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${focus.completedSessions} sessions done'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (focus.taskTitle != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.task_alt),
                title: Text(focus.taskTitle!),
                trailing: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => focus.attachTask(null),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (var i = 0; i < FocusProvider.presets.length; i++)
                ChoiceChip(
                  label: Text(
                      '${FocusProvider.presets[i].$1}/${FocusProvider.presets[i].$2}'),
                  selected: focus.presetIndex == i,
                  onSelected: (_) => focus.setPreset(i),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                icon: const Icon(Icons.restart_alt),
                tooltip: 'Reset',
                onPressed: focus.reset,
              ),
              const SizedBox(width: 16),
              FilledButton.icon(
                onPressed: focus.running ? focus.pause : focus.start,
                icon: Icon(focus.running ? Icons.pause : Icons.play_arrow),
                label: Text(focus.running ? 'Pause' : 'Start'),
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                icon: const Icon(Icons.skip_next),
                tooltip: 'Skip phase',
                onPressed: focus.skipPhase,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('Focus on a task',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (activeTasks.isEmpty)
            const Text('No active tasks right now.')
          else
            for (final task in activeTasks.take(8))
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: Text(task.title),
                  subtitle: Text(task.category),
                  trailing: focus.taskTitle == task.title
                      ? const Icon(Icons.check_circle, color: AppColors.success)
                      : null,
                  onTap: () => focus.attachTask(task.title),
                ),
              ),
        ],
      ),
    );
  }
}
