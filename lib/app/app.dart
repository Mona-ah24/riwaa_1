import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/notifications/azkar_notifier.dart';
import '../core/notifications/local_notifications.dart';
import '../core/notifications/prayer_reminders.dart';
import '../features/reminders/presentation/azkar_reminder_controller.dart';
import '../features/azkar/data/empty_azkar_repository.dart';
import '../features/azkar/domain/azkar_repository.dart';
import '../features/azkar/presentation/azkar_state.dart';
import '../features/prayer_times/data/aladhan_repository.dart';
import '../features/prayer_times/data/geolocator_prayer_location.dart';
import '../features/prayer_times/domain/city.dart';
import '../features/prayer_times/domain/prayer_times_repository.dart';
import '../features/prayer_times/presentation/prayer_controller.dart';
import '../features/quran/domain/quran_repository.dart';
import '../features/quran/presentation/reading_preferences.dart';
import '../features/quran/presentation/reading_state.dart';
import '../features/tasbeeh/presentation/tasbeeh_screen.dart';
import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/domain/repositories/settings_repository.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import '../features/statistics/data/activity_log.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class RiwaaApp extends StatefulWidget {
  const RiwaaApp({
    super.key,
    required this.repository,
    required this.initial,
    this.preferences,
    this.quran,
    this.azkar = const EmptyAzkarRepository(),
    this.cities = const [],
    this.activity,
    this.prayerRepository,
    this.prayerLocation = const GeolocatorPrayerLocation(),
    this.reminders,
    this.azkarNotifier,
    this.activatePrayerRefresh = false,
  });

  final SettingsRepository repository;
  final AppSettings initial;
  final SharedPreferences? preferences;
  final QuranRepository? quran;
  final AzkarRepository azkar;
  final List<City> cities;
  final ActivityLog? activity;
  final PrayerTimesRepository? prayerRepository;
  final DevicePrayerLocation prayerLocation;
  final PrayerReminders? reminders;
  final AzkarNotifier? azkarNotifier;
  final bool activatePrayerRefresh;

  @override
  State<RiwaaApp> createState() => _RiwaaAppState();
}

class _RiwaaAppState extends State<RiwaaApp> with WidgetsBindingObserver {
  late final _reading = ReadingState(widget.preferences);
  late final _readingPreferences = ReadingPreferences(widget.preferences);
  late final _azkar = AzkarState(widget.preferences);
  late final _tasbeeh = TasbeehSession(widget.preferences);
  late final _prayers = PrayerController(
    widget.prayerRepository ?? AlAdhanRepository(),
    widget.prayerLocation,
    widget.reminders ?? LocalPrayerReminders(),
    widget.preferences,
    cities: widget.cities,
    initialReminders: widget.initial.prayerReminders,
    saveReminders: widget.repository.saveReminders,
  );
  late final _azkarReminders = AzkarReminderController(
    widget.azkarNotifier ?? LocalAzkarNotifier(),
    widget.preferences,
  );
  late final _router = createRouter(
    azkarReminders: _azkarReminders,
    quran: widget.quran,
    reading: _reading,
    readingPreferences: _readingPreferences,
    azkar: widget.azkar,
    azkarState: _azkar,
    prayers: _prayers,
    tasbeeh: _tasbeeh,
    qiblaLocation: widget.prayerLocation,
    activity: widget.activity,
    preferences: widget.preferences,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.activity case final log?) {
      _azkar.onCompleted = (key) => log.once('dhikr', key);
      _tasbeeh.onIncrement = (phrase) => log.add('tasbeeh', '$phrase');
      _reading.onRead = (ayahs, surahs) {
        for (final a in ayahs) {
          log.once('ayah', '$a');
        }
        for (final s in surahs) {
          log.once('surah', '$s');
        }
      };
    }
    if (widget.activatePrayerRefresh) {
      _prayers.start();
      LocalNotifications.tapped.addListener(_openFromNotification);
      // بعد أول إطار حتى يكون الموجّه جاهزًا.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || !LocalNotifications.supported) return;
        try {
          await LocalNotifications.init();
          await _azkarReminders.sync();
        } catch (e) {
          debugPrint('Riwaa notifications unavailable: ${e.runtimeType}');
        }
      });
    }
  }

  void _openFromNotification() {
    final route = LocalNotifications.tapped.value;
    if (route != null && mounted) _router.go(route);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.activatePrayerRefresh && state == AppLifecycleState.resumed) {
      _prayers.resume();
      _azkarReminders.sync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    LocalNotifications.tapped.removeListener(_openFromNotification);
    _router.dispose();
    _azkarReminders.dispose();
    _reading.dispose();
    _readingPreferences.dispose();
    _azkar.dispose();
    _tasbeeh.dispose();
    _prayers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsCubit(widget.repository, widget.initial),
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) => MaterialApp.router(
          title: 'رِواء',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: switch (settings.theme) {
            AppThemePreference.light => ThemeMode.light,
            AppThemePreference.dark => ThemeMode.dark,
            AppThemePreference.system => ThemeMode.system,
          },
          routerConfig: _router,
        ),
      ),
    );
  }
}
