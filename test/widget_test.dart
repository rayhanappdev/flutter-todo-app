import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/app.dart';
import 'package:flutter_todo_app/providers/focus_provider.dart';
import 'package:flutter_todo_app/providers/settings_provider.dart';
import 'package:flutter_todo_app/providers/tasks_provider.dart';
import 'package:flutter_todo_app/services/storage_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('app boots to Today with seed content and all tabs',
      (tester) async {
    final dir = Directory.systemTemp.createTempSync('kajbd_widget_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final storage = StorageService(overrideDir: dir);
    final tasks = TasksProvider(storage);
    final settings = SettingsProvider(storage);
    await tester.runAsync(() async {
      await settings.load();
      await tasks.load();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: tasks),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider(create: (_) => FocusProvider()),
        ],
        child: const KajApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('KajBD'), findsWidgets);
    expect(find.text('New task'), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
