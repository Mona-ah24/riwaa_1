import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<AppSettings> load() async {
    final row = await _db.select(_db.settingsRows).getSingle();
    return AppSettings(
      theme:
          AppThemePreference.values.asNameMap()[row.themeMode] ??
          AppThemePreference.system,
      prayerReminders: row.prayerReminders,
    );
  }

  @override
  Future<void> saveReminders(bool enabled) async {
    await _db
        .update(_db.settingsRows)
        .write(SettingsRowsCompanion(prayerReminders: Value(enabled)));
  }

  @override
  Future<void> saveTheme(AppThemePreference theme) async {
    await _db
        .update(_db.settingsRows)
        .write(SettingsRowsCompanion(themeMode: Value(theme.name)));
  }
}
