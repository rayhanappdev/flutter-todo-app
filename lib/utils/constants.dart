/// App-wide constants for KajBD.
class AppConstants {
  AppConstants._();

  static const String appName = 'KajBD';
  static const String appTagline = 'Plan your day, finish your kaj.';
  static const String author = 'Md Rabbi Rayhan';
  static const String version = '1.0.0';

  static const String tasksFile = 'kajbd_tasks.json';
  static const String categoriesFile = 'kajbd_categories.json';
  static const String settingsFile = 'kajbd_settings.json';

  static const List<String> defaultCategories = [
    'Work',
    'Personal',
    'Study',
    'Health',
    'Finance',
  ];
}
