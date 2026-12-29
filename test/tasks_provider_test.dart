import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/models/task_item.dart';
import 'package:flutter_todo_app/providers/tasks_provider.dart';
import 'package:flutter_todo_app/services/storage_service.dart';
import 'package:flutter_todo_app/utils/task_utils.dart';

void main() {
  late Directory dir;
  late TasksProvider provider;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('kajbd_provider_');
    provider = TasksProvider(StorageService(overrideDir: dir));
    await provider.load();
  });

  tearDown(() => dir.deleteSync(recursive: true));

  test('first launch seeds labelled sample tasks and categories', () {
    expect(provider.loaded, isTrue);
    expect(provider.tasks, isNotEmpty);
    expect(provider.tasks.every((t) => t.isSample), isTrue);
    expect(provider.categories,
        containsAll(['Work', 'Personal', 'Study', 'Health', 'Finance']));
  });

  test('add, complete and reopen a task', () {
    final task = provider.addTask(title: 'New kaj', category: 'Work');
    expect(provider.byId(task.id), isNotNull);
    provider.toggleCompleted(task.id);
    expect(provider.byId(task.id)!.completed, isTrue);
    expect(provider.byId(task.id)!.completedAt, isNotNull);
    provider.toggleCompleted(task.id);
    expect(provider.byId(task.id)!.completed, isFalse);
    expect(provider.byId(task.id)!.completedAt, isNull);
  });

  test('star, subtask toggle and duplicate', () {
    final task = provider.addTask(
      title: 'With steps',
      subtasks: const [Subtask(id: 's1', title: 'Step one')],
    );
    provider.toggleStarred(task.id);
    expect(provider.byId(task.id)!.starred, isTrue);
    provider.toggleSubtask(task.id, 's1');
    expect(provider.byId(task.id)!.subtasks.single.done, isTrue);
    final copy = provider.duplicate(task.id)!;
    expect(copy.title, 'With steps (copy)');
    expect(copy.subtasks.single.done, isFalse);
    expect(copy.id, isNot(task.id));
  });

  test('archive, trash, restore, delete forever, empty trash', () {
    final a = provider.addTask(title: 'A');
    final b = provider.addTask(title: 'B');
    provider.archive(a.id);
    expect(provider.archived.map((t) => t.id), contains(a.id));
    provider.unarchive(a.id);
    expect(provider.archived.map((t) => t.id), isNot(contains(a.id)));

    provider.trash(a.id);
    provider.trash(b.id);
    expect(provider.trashed.length, greaterThanOrEqualTo(2));
    provider.restore(a.id);
    expect(provider.byId(a.id)!.trashed, isFalse);
    provider.deleteForever(b.id);
    expect(provider.byId(b.id), isNull);

    final c = provider.addTask(title: 'C');
    provider.trash(c.id);
    provider.emptyTrash();
    expect(provider.trashed, isEmpty);
  });

  test('custom categories: add, use, remove moves tasks to Personal', () {
    expect(provider.addCategory('Freelance'), isTrue);
    expect(provider.addCategory('Freelance'), isFalse);
    final task = provider.addTask(title: 'Client work', category: 'Freelance');
    provider.removeCategory('Freelance');
    expect(provider.categories, isNot(contains('Freelance')));
    expect(provider.byId(task.id)!.category, 'Personal');
  });

  test('query applies search and status filters', () {
    provider.addTask(title: 'Unique zebra task');
    final found = provider.query(search: 'zebra');
    expect(found.single.title, 'Unique zebra task');
    final starred = provider.query(status: StatusFilter.starred);
    expect(starred.every((t) => t.starred), isTrue);
  });

  test('tasks persist across provider instances', () async {
    provider.addTask(title: 'Persist me');
    // Let the queued atomic write finish.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final reloaded = TasksProvider(StorageService(overrideDir: dir));
    await reloaded.load();
    expect(
      reloaded.tasks.any((t) => t.title == 'Persist me'),
      isTrue,
    );
    expect(reloaded.tasks.any((t) => t.isSample), isTrue);
  });
}
