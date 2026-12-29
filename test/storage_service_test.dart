import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/models/app_settings.dart';
import 'package:flutter_todo_app/models/task_item.dart';
import 'package:flutter_todo_app/services/export_service.dart';
import 'package:flutter_todo_app/services/storage_service.dart';

void main() {
  late Directory dir;
  late StorageService storage;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('kajbd_storage_');
    storage = StorageService(overrideDir: dir);
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('loadTasks returns null on first launch', () async {
    expect(await storage.loadTasks(), isNull);
    expect(await storage.loadCategories(), isNull);
  });

  test('tasks round-trip through atomic JSON file', () async {
    final now = DateTime(2026, 12, 29);
    final tasks = [
      TaskItem(
        id: '1',
        title: 'Saved task',
        category: 'Work',
        priority: TaskPriority.urgent,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    await storage.saveTasks(tasks);
    final loaded = await storage.loadTasks();
    expect(loaded!.single.title, 'Saved task');
    expect(loaded.single.priority, TaskPriority.urgent);
    // No temp file left behind after the rename.
    expect(
      dir.listSync().where((f) => f.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('corrupt file is treated as first launch', () async {
    File('${dir.path}/kajbd_tasks.json').writeAsStringSync('not json{{{');
    expect(await storage.loadTasks(), isNull);
  });

  test('settings round-trip with defaults', () async {
    expect((await storage.loadSettings()).themeModeIndex, 0);
    await storage.saveSettings(const AppSettings(
      themeModeIndex: 2,
      sort: TaskSort.priority,
      defaultCategory: 'Work',
      defaultPriority: TaskPriority.high,
      showCompleted: false,
    ));
    final loaded = await storage.loadSettings();
    expect(loaded.themeModeIndex, 2);
    expect(loaded.sort, TaskSort.priority);
    expect(loaded.defaultCategory, 'Work');
    expect(loaded.defaultPriority, TaskPriority.high);
    expect(loaded.showCompleted, isFalse);
  });

  test('export markdown groups by category and marks done tasks', () {
    final now = DateTime(2026, 12, 29);
    final markdown = ExportService.toMarkdown(
      [
        TaskItem(
          id: '1',
          title: 'Open task',
          category: 'Work',
          tags: const ['q4'],
          subtasks: const [Subtask(id: 's', title: 'Step', done: true)],
          createdAt: now,
          updatedAt: now,
        ),
        TaskItem(
          id: '2',
          title: 'Done task',
          category: 'Work',
          completed: true,
          createdAt: now,
          updatedAt: now,
        ),
        TaskItem(
          id: '3',
          title: 'Trashed task',
          trashed: true,
          createdAt: now,
          updatedAt: now,
        ),
      ],
      generatedAt: now,
    );
    expect(markdown, contains('# KajBD tasks'));
    expect(markdown, contains('## Work'));
    expect(markdown, contains('- [ ] Open task'));
    expect(markdown, contains('- [x] Done task'));
    expect(markdown, contains('#q4'));
    expect(markdown, isNot(contains('Trashed task')));
  });
}
