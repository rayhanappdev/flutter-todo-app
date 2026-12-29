import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/task_item.dart';
import '../utils/constants.dart';

/// JSON-file persistence in the app documents directory.
///
/// Writes are atomic (write to a temp file, then rename) so a crash mid-save
/// cannot corrupt the user's tasks. An override directory can be injected
/// in tests.
class StorageService {
  StorageService({this._overrideDir});

  final Directory? _overrideDir;
  Directory? _dir;

  Future<Directory> _baseDir() async {
    if (_dir != null) return _dir!;
    final dir = _overrideDir ?? await getApplicationDocumentsDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  Future<File> _file(String name) async =>
      File('${(await _baseDir()).path}/$name');

  Future<Object?> _readJson(String name) async {
    final file = await _file(name);
    if (!await file.exists()) return null;
    try {
      return jsonDecode(await file.readAsString());
    } on FormatException {
      return null;
    }
  }

  /// Writes to the same file are queued so rapid saves cannot race each
  /// other on the temp file; the last queued write wins.
  final Map<String, Future<void>> _writeQueue = {};

  Future<void> _writeJson(String name, Object value) {
    final previous = _writeQueue[name] ?? Future<void>.value();
    final next = previous.then((_) async {
      final file = await _file(name);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(value), flush: true);
      await tmp.rename(file.path);
    });
    _writeQueue[name] = next.catchError((_) {});
    return next;
  }

  /// Returns null when no tasks file exists yet (first launch).
  Future<List<TaskItem>?> loadTasks() async {
    final raw = await _readJson(AppConstants.tasksFile);
    if (raw is! List) return null;
    return raw
        .whereType<Map<String, dynamic>>()
        .map(TaskItem.fromJson)
        .toList();
  }

  Future<void> saveTasks(List<TaskItem> tasks) =>
      _writeJson(AppConstants.tasksFile, tasks.map((t) => t.toJson()).toList());

  Future<List<String>?> loadCategories() async {
    final raw = await _readJson(AppConstants.categoriesFile);
    if (raw is! List) return null;
    return raw.whereType<String>().toList();
  }

  Future<void> saveCategories(List<String> categories) =>
      _writeJson(AppConstants.categoriesFile, categories);

  Future<AppSettings> loadSettings() async {
    final raw = await _readJson(AppConstants.settingsFile);
    if (raw is Map<String, dynamic>) return AppSettings.fromJson(raw);
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) =>
      _writeJson(AppConstants.settingsFile, settings.toJson());
}
