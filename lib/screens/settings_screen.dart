import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../models/task_item.dart';
import '../providers/settings_provider.dart';
import '../providers/tasks_provider.dart';
import '../utils/constants.dart';
import '../widgets/section_header.dart';
import 'archive_trash_screen.dart';
import 'export_screen.dart';
import 'focus_screen.dart';

/// Settings: theme, sort order, defaults, categories, archive/trash,
/// export, focus timer and about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    final tasks = context.watch<TasksProvider>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(title: 'Appearance'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                    value: 0, icon: Icon(Icons.brightness_auto), label: Text('System')),
                ButtonSegment(
                    value: 1, icon: Icon(Icons.light_mode), label: Text('Light')),
                ButtonSegment(
                    value: 2, icon: Icon(Icons.dark_mode), label: Text('Dark')),
              ],
              selected: {settings.themeModeIndex},
              onSelectionChanged: (value) =>
                  settingsProvider.setThemeModeIndex(value.first),
            ),
          ),
        ),
        const SectionHeader(title: 'Task lists'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.sort),
                title: const Text('Sort order'),
                trailing: DropdownButton<TaskSort>(
                  value: settings.sort,
                  underline: const SizedBox.shrink(),
                  onChanged: (value) {
                    if (value != null) settingsProvider.setSort(value);
                  },
                  items: [
                    for (final sort in TaskSort.values)
                      DropdownMenuItem(value: sort, child: Text(sort.label)),
                  ],
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.check_circle_outline),
                title: const Text('Show completed on Today'),
                value: settings.showCompleted,
                onChanged: settingsProvider.setShowCompleted,
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'New task defaults'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: const Text('Default category'),
                trailing: DropdownButton<String>(
                  value: tasks.categories.contains(settings.defaultCategory)
                      ? settings.defaultCategory
                      : null,
                  underline: const SizedBox.shrink(),
                  onChanged: (value) {
                    if (value != null) {
                      settingsProvider.setDefaultCategory(value);
                    }
                  },
                  items: [
                    for (final category in tasks.categories)
                      DropdownMenuItem(
                          value: category, child: Text(category)),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Default priority'),
                trailing: DropdownButton<TaskPriority>(
                  value: settings.defaultPriority,
                  underline: const SizedBox.shrink(),
                  onChanged: (value) {
                    if (value != null) {
                      settingsProvider.setDefaultPriority(value);
                    }
                  },
                  items: [
                    for (final priority in TaskPriority.values)
                      DropdownMenuItem(
                          value: priority, child: Text(priority.label)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'Categories'),
        Card(
          child: Column(
            children: [
              for (final category in tasks.categories)
                ListTile(
                  leading: const Icon(Icons.label_outline),
                  title: Text(category),
                  subtitle: Text(
                      '${tasks.visible.where((t) => t.category == category).length} tasks'),
                  trailing: category == 'Personal'
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Remove (tasks move to Personal)',
                          onPressed: () => tasks.removeCategory(category),
                        ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Add category'),
                onTap: () => _addCategory(context),
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'More'),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Focus timer'),
                subtitle: const Text('Pomodoro 25/5 and more'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FocusScreen())),
              ),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: const Text('Archive & trash'),
                subtitle: Text(
                    '${tasks.archived.length} archived · ${tasks.trashed.length} in trash'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const ArchiveTrashScreen())),
              ),
              ListTile(
                leading: const Icon(Icons.ios_share_outlined),
                title: const Text('Export tasks'),
                subtitle: const Text('Markdown or plain text, copy anywhere'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ExportScreen())),
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'About'),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.task_alt)),
            title: const Text('${AppConstants.appName} ${AppConstants.version}'),
            subtitle: const Text(
                '${AppConstants.appTagline}\nBy ${AppConstants.author}'),
            isThreeLine: true,
          ),
        ),
      ],
    );
  }

  Future<void> _addCategory(BuildContext context) async {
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
    if (name != null && context.mounted) {
      context.read<TasksProvider>().addCategory(name);
    }
  }
}
