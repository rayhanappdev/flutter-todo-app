import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../models/task_item.dart';
import '../services/storage_service.dart';

/// Owns [AppSettings] and persists every change.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;

  ThemeMode get themeMode => switch (_settings.themeModeIndex) {
        1 => ThemeMode.light,
        2 => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> load() async {
    _settings = await _storage.loadSettings();
    notifyListeners();
  }

  void _update(AppSettings next) {
    _settings = next;
    notifyListeners();
    _storage.saveSettings(next);
  }

  void setThemeModeIndex(int index) =>
      _update(_settings.copyWith(themeModeIndex: index));
  void setSort(TaskSort sort) => _update(_settings.copyWith(sort: sort));
  void setDefaultCategory(String category) =>
      _update(_settings.copyWith(defaultCategory: category));
  void setDefaultPriority(TaskPriority priority) =>
      _update(_settings.copyWith(defaultPriority: priority));
  void setShowCompleted(bool value) =>
      _update(_settings.copyWith(showCompleted: value));
}
