import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/tasks_provider.dart';
import '../utils/formatters.dart';
import '../utils/task_utils.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/task_list_view.dart';

/// Week-strip calendar: pick a day, see its tasks. Navigate weeks with
/// the arrows or by swiping the strip horizontally.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selected;
  late DateTime _weekAnchor;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    _weekAnchor = _selected;
  }

  void _moveWeek(int weeks) {
    setState(() {
      _weekAnchor = _weekAnchor.add(Duration(days: 7 * weeks));
      _selected = _selected.add(Duration(days: 7 * weeks));
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();
    final sort = context.watch<SettingsProvider>().settings.sort;
    if (!provider.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    final days = weekDays(_weekAnchor);
    final dayTasks = sortTasks(
      provider.visible.where((t) => t.isDueOn(_selected)),
      sort,
    );
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => _moveWeek(-1),
            ),
            Expanded(
              child: Text(
                '${Formatters.shortDate(days.first)} – ${Formatters.date(days.last)}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => _moveWeek(1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selected = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: day == _selected
                          ? scheme.primary
                          : scheme.surfaceContainerHighest
                              .withValues(alpha: .5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          Formatters.dayName(day),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: day == _selected
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color:
                                day == _selected ? scheme.onPrimary : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        CircleAvatar(
                          radius: 3,
                          backgroundColor: provider.visible
                                  .any((t) => t.isDueOn(day) && !t.completed)
                              ? (day == _selected
                                  ? scheme.onPrimary
                                  : scheme.primary)
                              : Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        SectionHeader(
          title: Formatters.date(_selected),
          count: dayTasks.length,
        ),
        if (dayTasks.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: EmptyState(
              icon: Icons.event_note_outlined,
              title: 'No tasks this day',
              message: 'Pick another day or add a task with this due date.',
            ),
          )
        else
          TaskListView(tasks: dayTasks, shrinkWrap: true),
      ],
    );
  }
}
