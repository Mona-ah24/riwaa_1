import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/azkar/domain/azkar_repository.dart';
import '../../features/azkar/presentation/azkar_screens.dart';
import '../../features/azkar/presentation/azkar_state.dart';
import '../../features/azkar/presentation/personal_azkar_screen.dart';
import '../../features/prayer_times/domain/prayer_times_repository.dart';
import '../../features/prayer_times/presentation/prayer_controller.dart';
import '../../features/prayer_times/presentation/prayer_times_screen.dart';
import '../../features/qibla/presentation/qibla_screen.dart';
import '../../features/quran/domain/quran_repository.dart';
import '../../features/quran/presentation/quran_screens.dart';
import '../../features/quran/presentation/reading_preferences.dart';
import '../../features/quran/presentation/reading_state.dart';
import '../../features/reminders/presentation/azkar_reminder_controller.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/statistics/data/activity_log.dart';
import '../../features/statistics/presentation/statistics_screen.dart';
import '../../features/tasbeeh/presentation/tasbeeh_screen.dart';
import '../home/home_page.dart';
import '../shell/app_shell.dart';

GoRouter createRouter({
  required QuranRepository? quran,
  required ReadingState reading,
  required ReadingPreferences readingPreferences,
  required AzkarRepository azkar,
  required AzkarState azkarState,
  required PrayerController prayers,
  required TasbeehSession tasbeeh,
  required AzkarReminderController azkarReminders,
  required DevicePrayerLocation qiblaLocation,
  SharedPreferences? preferences,
  ActivityLog? activity,
}) {
  final root = GlobalKey<NavigatorState>();
  StatefulShellBranch branch(
    String path,
    GoRouterWidgetBuilder builder, {
    List<RouteBase> routes = const [],
  }) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: builder, routes: routes)],
  );

  return GoRouter(
    navigatorKey: root,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch('/', (_, _) => HomePage(prayers: prayers, reading: reading)),
          branch(
            '/quran',
            (_, _) => SafeArea(
              bottom: false,
              child: QuranIndexScreen(repository: quran, reading: reading),
            ),
            routes: [
              GoRoute(
                path: 'reader',
                parentNavigatorKey: root,
                builder: (context, state) => Scaffold(
                  appBar: AppBar(title: const Text('المصحف')),
                  body: SafeArea(
                    top: false,
                    child: ListenableBuilder(
                      listenable: readingPreferences,
                      builder: (_, _) => QuranReaderScreen(
                        repository: quran,
                        pageId: state.uri.queryParameters['page'],
                        settings: readingPreferences,
                        reading: reading,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          branch(
            '/adhkar',
            (_, _) => SafeArea(
              bottom: false,
              child: AzkarScreen(repository: azkar, state: azkarState),
            ),
            routes: [
              GoRoute(
                path: 'personal',
                parentNavigatorKey: root,
                builder: (_, _) => Scaffold(
                  appBar: AppBar(title: const Text('الأذكار والأدعية')),
                  body: SafeArea(
                    top: false,
                    child: PersonalAzkarScreen(state: azkarState),
                  ),
                ),
              ),
              GoRoute(
                path: 'counter',
                parentNavigatorKey: root,
                builder: (_, state) => Scaffold(
                  appBar: AppBar(title: const Text('الأذكار والأدعية')),
                  body: SafeArea(
                    top: false,
                    child: DhikrCounterScreen(
                      repository: azkar,
                      state: azkarState,
                      categoryId:
                          state.uri.queryParameters['category'] ?? 'morning',
                      itemId: state.uri.queryParameters['item'],
                    ),
                  ),
                ),
              ),
            ],
          ),
          branch(
            '/tasbeeh',
            (_, _) =>
                SafeArea(bottom: false, child: TasbeehScreen(session: tasbeeh)),
          ),
          branch(
            '/prayer',
            (_, _) => SafeArea(
              bottom: false,
              child: PrayerTimesScreen(controller: prayers),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/statistics',
        builder: (_, _) => Scaffold(
          appBar: AppBar(),
          body: SafeArea(top: false, child: StatisticsScreen(log: activity)),
        ),
      ),
      GoRoute(
        path: '/qibla',
        builder: (_, _) => Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            top: false,
            child: QiblaScreen(
              device: qiblaLocation,
              cities: prayers.cities,
              preferences: preferences,
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => SettingsPage(
          prayers: prayers,
          reading: readingPreferences,
          azkarReminders: azkarReminders,
        ),
      ),
    ],
  );
}
