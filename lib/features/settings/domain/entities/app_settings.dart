enum AppThemePreference { light, dark, system }

class AppSettings {
  const AppSettings({
    this.theme = AppThemePreference.system,
    this.prayerReminders = false,
  });

  final AppThemePreference theme;
  final bool prayerReminders;

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.prayerReminders == prayerReminders;

  @override
  int get hashCode => Object.hash(theme, prayerReminders);
}
