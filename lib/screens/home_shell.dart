import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';
import '../widgets/quick_add_sheet.dart';
import 'all_tasks_screen.dart';
import 'calendar_screen.dart';
import 'editor_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';
import 'upcoming_screen.dart';

/// Bottom-navigation shell: Today, Upcoming, All, Calendar, Insights,
/// Settings. The FAB opens quick-add; long-press opens the full editor.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = [
    'Today',
    'Upcoming',
    'All tasks',
    'Calendar',
    'Insights',
    'Settings',
  ];

  static const _pages = [
    TodayScreen(),
    UpcomingScreen(),
    AllTasksScreen(),
    CalendarScreen(),
    InsightsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.task_alt),
            const SizedBox(width: 8),
            Text('${AppConstants.appName} · ${_titles[_index]}'),
          ],
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_index),
          child: _pages[_index],
        ),
      ),
      floatingActionButton: GestureDetector(
        onLongPress: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EditorScreen()),
        ),
        child: FloatingActionButton.extended(
          onPressed: () => showQuickAdd(context),
          icon: const Icon(Icons.add),
          label: const Text('New task'),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today),
              label: 'Today'),
          NavigationDestination(
              icon: Icon(Icons.schedule_outlined),
              selectedIcon: Icon(Icons.schedule),
              label: 'Upcoming'),
          NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'All'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Calendar'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Insights'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings'),
        ],
      ),
    );
  }
}
