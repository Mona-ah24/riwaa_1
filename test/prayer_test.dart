import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riwaa_app/core/notifications/prayer_reminders.dart';
import 'package:riwaa_app/app/theme/app_theme.dart';
import 'package:riwaa_app/features/prayer_times/data/aladhan_repository.dart';
import 'package:riwaa_app/features/prayer_times/presentation/location_form.dart';
import 'package:riwaa_app/features/prayer_times/presentation/prayer_times_screen.dart';
import 'package:riwaa_app/features/prayer_times/data/bundled_cities.dart';
import 'package:riwaa_app/features/prayer_times/domain/city.dart';
import 'package:riwaa_app/features/prayer_times/domain/prayer_times_repository.dart';
import 'package:riwaa_app/features/prayer_times/presentation/prayer_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as location;

final time = DateTime.utc(2026, 12, 26, 17);
Map<String, dynamic> day(int day) {
  final date = '2026-12-${day.toString().padLeft(2, '0')}';
  return {
    'timings': {
      for (final e in {
        'Fajr': '05:37',
        'Sunrise': '06:59',
        'Dhuhr': '12:24',
        'Asr': '15:28',
        'Maghrib': '17:49',
        'Isha': '19:19',
      }.entries)
        e.key: '${date}T${e.value}:00+03:00',
    },
    'date': {
      'gregorian': {'date': '$day-12-2026'},
      'hijri': {'date': '17-07-1448'},
    },
    'meta': {
      'timezone': 'Asia/Riyadh',
      'method': {'id': 4, 'name': 'Umm Al-Qura University, Makkah'},
    },
  };
}

http.Response response() => http.Response(
  jsonEncode({
    'code': 200,
    'data': [day(26), day(27)],
  }),
  200,
);

class Device implements DevicePrayerLocation {
  bool fail = true;
  bool? asked;
  @override
  Future<PrayerPlace> locate({required bool askPermission}) async {
    asked = askPermission;
    if (fail) throw const LocationIssue(LocationFailure.noFix);
    return const PrayerPlace.gps(21.4858, 39.1925);
  }
}

class Reminders implements PrayerReminders {
  bool allowed = false;
  int clears = 0, schedules = 0;
  @override
  bool get supported => true;
  @override
  Future<void> clear() async {
    clears++;
  }

  @override
  Future<bool> permitted({required bool request}) async => allowed;
  @override
  Future<int> schedule(PrayerCalendar calendar, DateTime now) async {
    schedules++;
    return calendar.future(now).length;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(tz.initializeTimeZones);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'calendar parses API UTC offset and shows next-day Fajr after Isha',
    () async {
      final calls = <Uri>[];
      final repo = AlAdhanRepository(
        MockClient((req) async {
          calls.add(req.url);
          return req.url.path.endsWith('/12')
              ? response()
              : http.Response('{"code":200,"data":[]}', 200);
        }),
      );
      addTearDown(repo.close);
      final result = await repo.load(
        const PrayerPlace.gps(21.4858, 39.1925),
        4,
        time,
      );
      expect(calls.first.host, 'api.aladhan.com');
      expect(calls.first.path, '/v1/calendar/2026/12');
      expect(calls.first.queryParameters['latitude'], '21.4858');
      expect(calls.first.queryParameters['method'], '4');
      expect(calls.last.path, '/v1/calendar/2027/1');
      final snapshot = result.snapshot('GPS', time)!;
      expect(snapshot.zone, 'Asia/Riyadh');
      expect(snapshot.nextPrayer, Prayer.fajr);
      expect(snapshot.nextTime, '05:37');
      expect(snapshot.isTomorrow, isTrue);
      expect(snapshot.countdown, '09:37');
      expect(snapshot.times[Prayer.maghrib], '17:49');
    },
  );
  const jeddah = City(
    id: 'jeddah',
    nameAr: 'جدة',
    countryAr: 'السعودية',
    countryCode: 'SA',
    lat: 21.5428,
    lng: 39.1728,
  );
  http.Response reply(http.BaseRequest req) => req.url.path.endsWith('/12')
      ? response()
      : http.Response('{"code":200,"data":[]}', 200);

  PrayerController controller(
    SharedPreferences prefs,
    Future<http.Response> Function(http.Request) handler, {
    DevicePrayerLocation? device,
    Duration timeout = const Duration(seconds: 12),
  }) {
    final c = PrayerController(
      AlAdhanRepository(MockClient(handler), timeout),
      device ?? Device(),
      Reminders(),
      prefs,
      cities: const [jeddah],
      clock: () => time,
    );
    addTearDown(c.dispose);
    return c;
  }

  test('timings suffix is removed and local clock is parsed', () {
    expect(AlAdhanRepository.cleanTiming('05:24 (+03)'), '05:24');
    final value = AlAdhanRepository.parseTiming(
      '05:24 (+03)',
      '2026-12-26',
      location.getLocation('Asia/Riyadh'),
    );
    expect(value, DateTime.utc(2026, 12, 26, 2, 24));
  });

  test('nearest bundled city, and none when far away', () async {
    final cities = await loadCities(rootBundle);
    expect(cities, hasLength(31));
    expect(cities.map((x) => x.id).toSet(), hasLength(cities.length));
    expect(
      cities.map((x) => x.id),
      containsAll(['arar', 'bahah', 'sakaka', 'marib', 'seiyun', 'tarim', 'qatn']),
    );
    expect(nearestCity(cities, 21.49, 39.19)?.id, 'jeddah');
    expect(nearestCity(cities, 12.79, 45.02)?.id, 'aden');
    expect(nearestCity(cities, 52.37, 4.9), isNull);
  });

  testWidgets('city list scrolls to the end and search finds every city', (
    tester,
  ) async {
    final cities = (await tester.runAsync(() => loadCities(rootBundle)))!;
    final c = PrayerController(
      AlAdhanRepository(MockClient((_) async => response())),
      Device(),
      Reminders(),
      null,
      cities: cities,
      clock: () => time,
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(child: LocationForm(controller: c)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اختاري مدينتك'));
    await tester.tap(find.text('اختاري مدينتك'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(cities.last.label),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text(cities.last.label), findsOneWidget);

    final search = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    for (final city in cities) {
      await tester.enterText(search, city.nameAr);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ListTile, city.label),
        findsOneWidget,
        reason: city.id,
      );
    }
  });

  test('12-hour clock and countdown use Arabic digits', () {
    expect(formatTime12('16:35'), '٤:٣٥ م');
    expect(formatTime12('00:05'), '١٢:٠٥ ص');
    expect(formatTime12('12:00'), '١٢:٠٠ م');
    expect(formatCountdown(const Duration(milliseconds: 400)), '٠٠:٠٠:٠١');
    expect(
      formatCountdown(const Duration(hours: 5, minutes: 7, seconds: 9)),
      '٠٥:٠٧:٠٩',
    );
  });

  testWidgets('countdown ticks, rolls over, and stops when hidden', (
    tester,
  ) async {
    // الفجر 05:37 بتوقيت الرياض = 02:37 بتوقيت UTC.
    var now = DateTime.utc(2026, 12, 26, 2, 36, 58);
    final c = PrayerController(
      AlAdhanRepository(MockClient((req) async => reply(req))),
      Device(),
      Reminders(),
      null,
      cities: const [jeddah],
      clock: () => now,
    );
    addTearDown(c.dispose);
    await tester.runAsync(() => c.selectCity(jeddah));

    Widget screen({required bool visible}) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: TickerMode(
          enabled: visible,
          child: PrayerTimesScreen(controller: c),
        ),
      ),
    );
    Future<void> advance(Duration by) async {
      now = now.add(by);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }

    await tester.pumpWidget(screen(visible: true));
    expect(find.text('متبقي ٠٠:٠٠:٠٢'), findsOneWidget);
    await advance(const Duration(seconds: 1));
    expect(find.text('متبقي ٠٠:٠٠:٠١'), findsOneWidget);

    // بعد الفجر بثانية: العدّ للظهر.
    await advance(const Duration(seconds: 2));
    expect(find.text('متبقي ٠٦:٤٦:٥٩'), findsOneWidget);

    await tester.pumpWidget(screen(visible: false));
    await advance(const Duration(seconds: 30));
    expect(find.text('متبقي ٠٦:٤٦:٥٩'), findsOneWidget);

    // بعد منتصف الليل في الرياض: المتبقي لفجر اليوم الجديد.
    now = DateTime.utc(2026, 12, 26, 21, 30);
    await tester.pumpWidget(screen(visible: true));
    await advance(Duration.zero);
    expect(find.text('متبقي ٠٥:٠٧:٠٠'), findsOneWidget);
  });

  test('source and city are restored; city choice replaces GPS', () async {
    final prefs = await SharedPreferences.getInstance();
    final calls = <Uri>[];
    Future<http.Response> handler(http.Request req) async {
      calls.add(req.url);
      return reply(req);
    }

    final device = Device()..fail = false;
    final c = controller(prefs, handler, device: device);
    await c.useCurrentLocation();
    expect(device.asked, isTrue);
    expect(c.source, 'gps');
    expect(c.city?.id, 'jeddah');
    expect(calls.first.queryParameters['latitude'], '21.4858');
    expect(prefs.getString('prayer.cache'), isNot(contains('21.4858')));
    expect(controller(prefs, handler).source, 'gps');

    calls.clear();
    await c.selectCity(jeddah);
    expect(calls.first.path, '/v1/calendar/2026/12');
    expect(calls.first.queryParameters['latitude'], '21.5428');
    final restored = controller(prefs, handler);
    expect(restored.source, 'city');
    expect(restored.city?.id, 'jeddah');
    expect(restored.snapshot?.location, 'جدة');
  });

  test('GPS failure keeps the saved city and its times', () async {
    final prefs = await SharedPreferences.getInstance();
    final c = controller(prefs, (req) async => reply(req));
    await c.selectCity(jeddah);
    await c.useCurrentLocation();
    expect(c.locationFailure, LocationFailure.noFix);
    expect(c.fetchFailed, isFalse);
    expect(c.source, 'city');
    expect(c.snapshot, isNotNull);
  });

  test('network failure retries once and keeps the saved table', () async {
    final prefs = await SharedPreferences.getInstance();
    await controller(prefs, (req) async => reply(req)).selectCity(jeddah);
    final saved = prefs.getString('prayer.cache');
    var requests = 0;
    final c = controller(prefs, (_) async {
      requests++;
      return http.Response('offline', 503);
    });
    expect(c.snapshot?.cached, isTrue);
    await c.refresh();
    // شهران، ولكل منهما محاولتان.
    expect(requests, 4);
    expect(c.fetchFailed, isTrue);
    expect(c.issue, PrayerController.networkMessage);
    expect(c.snapshot?.times[Prayer.fajr], '05:37');
    expect(prefs.getString('prayer.cache'), saved);
  });

  test('timeout ends in the failure path and shows the saved table', () async {
    final prefs = await SharedPreferences.getInstance();
    await controller(prefs, (req) async => reply(req)).selectCity(jeddah);
    final c = controller(
      prefs,
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    );
    await c.refresh();
    expect(c.busy, isFalse);
    expect(c.fetchFailed, isTrue);
    expect(c.snapshot?.cached, isTrue);
  });
  test('GPS can be turned off without supplying a city', () async {
    final prefs = await SharedPreferences.getInstance();
    final device = Device()..fail = false;
    final notifier = Reminders()..allowed = true;
    final repo = AlAdhanRepository(
      MockClient(
        (req) async => req.url.path.endsWith('/12')
            ? response()
            : http.Response('{"code":200,"data":[]}', 200),
      ),
    );
    final reminderSettings = <bool>[];
    final c = PrayerController(
      repo,
      device,
      notifier,
      prefs,
      clock: () => time,
      saveReminders: (value) async {
        reminderSettings.add(value);
      },
    );
    addTearDown(c.dispose);
    await c.useCurrentLocation();
    await c.toggleReminders(true);
    expect(c.enabled, isTrue);
    expect(c.snapshot, isNotNull);
    await c.clearLocation();
    expect(c.useGps, isFalse);
    expect(c.configured, isFalse);
    expect(c.snapshot, isNull);
    expect(c.enabled, isFalse);
    expect(notifier.clears, 1);
    expect(prefs.getString('prayer.source'), isNull);
    expect(prefs.getString('prayer.cache'), isNull);
    expect(reminderSettings, [true, false]);
  });
  test(
    'reminders are opt-in, refuse missing permissions and cancel when off',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final notifier = Reminders();
      final repo = AlAdhanRepository(
        MockClient(
          (req) async => req.url.path.endsWith('/12')
              ? response()
              : http.Response('{"code":200,"data":[]}', 200),
        ),
      );
      final saved = <bool>[];
      final c = PrayerController(
        repo,
        Device(),
        notifier,
        prefs,
        clock: () => time,
        saveReminders: (value) async {
          saved.add(value);
        },
      );
      addTearDown(c.dispose);
      expect(c.enabled, isFalse);
      await c.selectCity(jeddah);
      expect(notifier.schedules, 0);
      await c.toggleReminders(true);
      expect(c.enabled, isFalse);
      expect(notifier.schedules, 0);
      notifier.allowed = true;
      await c.toggleReminders(true);
      expect(c.enabled, isTrue);
      expect(notifier.schedules, 1);
      expect(saved.last, isTrue);
      await c.toggleReminders(false);
      expect(c.enabled, isFalse);
      expect(notifier.clears, 1);
      expect(saved.last, isFalse);
    },
  );
}
