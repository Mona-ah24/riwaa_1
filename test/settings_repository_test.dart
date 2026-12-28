import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/core/database/app_database.dart';
import 'package:riwaa_app/features/settings/data/repositories/drift_settings_repository.dart';
import 'package:riwaa_app/features/settings/domain/entities/app_settings.dart';

void main() {
  test('Drift keeps the theme and reminder preference independent', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = DriftSettingsRepository(db);
    expect(await settings.load(), const AppSettings());
    await settings.saveTheme(AppThemePreference.dark);
    await settings.saveReminders(true);
    expect(
      await settings.load(),
      const AppSettings(theme: AppThemePreference.dark, prayerReminders: true),
    );
    await settings.saveTheme(AppThemePreference.light);
    await settings.saveReminders(false);
    expect(
      await settings.load(),
      const AppSettings(theme: AppThemePreference.light),
    );
  });
}
