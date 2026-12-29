import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'features/azkar/data/bundled_azkar_repository.dart';
import 'features/azkar/data/empty_azkar_repository.dart';
import 'features/prayer_times/data/bundled_cities.dart';
import 'features/quran/data/tanzil_repository.dart';
import 'features/settings/data/repositories/drift_settings_repository.dart';
import 'features/statistics/data/activity_log.dart';

Future<T?> _load<T>(Future<T> Function() load) async {
  try {
    return await load();
  } catch (e) {
    debugPrint('Riwaa could not load $T: ${e.runtimeType}');
    return null;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  final database = AppDatabase();
  final repository = DriftSettingsRepository(database);
  final initial = repository.load();
  final preferences = _load(SharedPreferences.getInstance);
  final quran = _load(() => TanzilRepository.load(rootBundle));
  final azkar = _load(() => BundledAzkarRepository.load(rootBundle));
  final cities = _load(() => loadCities(rootBundle));
  runApp(
    RiwaaApp(
      repository: repository,
      activity: ActivityLog(database),
      initial: await initial,
      preferences: await preferences,
      quran: await quran,
      azkar: await azkar ?? const EmptyAzkarRepository(),
      cities: await cities ?? const [],
      activatePrayerRefresh: true,
    ),
  );
}
