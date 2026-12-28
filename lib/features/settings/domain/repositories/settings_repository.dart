import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  Future<AppSettings> load();
  Future<void> saveReminders(bool enabled);
  Future<void> saveTheme(AppThemePreference theme);
}
