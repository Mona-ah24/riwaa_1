import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'features/azkar/data/bundled_azkar_repository.dart';
import 'features/khatmah/data/quran_pages.dart';
import 'features/khatmah/presentation/khatmah_reminder.dart';
import 'features/seerah/data/drift_seerah_repository.dart';
import 'features/seerah/data/seerah_content.dart';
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
  // مشغل الخلفية: يُهيَّأ قبل أي AudioPlayer.
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    try {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.riwaa.app.audio',
        androidNotificationChannelName: 'تشغيل التلاوة',
        // أيقونة التطبيق الأحادية بدل شعار Flutter في إشعار التشغيل.
        androidNotificationIcon: 'drawable/ic_riwaa_notification',
        androidNotificationOngoing: true,
      );
    } catch (e) {
      debugPrint('Riwaa audio background unavailable: ${e.runtimeType}');
    }
  }
  final database = AppDatabase();
  final repository = DriftSettingsRepository(database);
  final initial = repository.load();
  final seerah = DriftSeerahRepository(database);
  final seerahContent = _load(() => SeerahContent.load(rootBundle));
  final quranPages = _load(() => QuranPages.load(rootBundle));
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
      database: database,
      seerah: seerah,
      khatmahReminder: LocalKhatmahReminder(),
      quranPages: await quranPages,
      azkar: await azkar ?? const EmptyAzkarRepository(),
      cities: await cities ?? const [],
      activatePrayerRefresh: true,
    ),
  );
  // تحميل محتوى السيرة إلى قاعدة البيانات بعد أول إطار.
  final content = await seerahContent;
  if (content != null) {
    try {
      await seerah.ensureLoaded(content);
    } catch (e) {
      debugPrint('Riwaa seerah content not loaded: ${e.runtimeType}');
    }
  }
}
