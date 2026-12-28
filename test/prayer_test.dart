import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riwaa_app/core/notifications/prayer_reminders.dart';
import 'package:riwaa_app/features/prayer_times/data/aladhan_repository.dart';
import 'package:riwaa_app/features/prayer_times/domain/prayer_times_repository.dart';
import 'package:riwaa_app/features/prayer_times/presentation/prayer_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;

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
    if (fail) throw const LocationIssue('GPS off');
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
  test(
    'remembered city fallback only runs when enabled; data caches without raw coordinates',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final calls = <Uri>[];
      var online = true;
      AlAdhanRepository newRepo() => AlAdhanRepository(
        MockClient((req) async {
          calls.add(req.url);
          if (!online) return http.Response('offline', 503);
          return req.url.path.endsWith('/12')
              ? response()
              : http.Response('{"code":200,"data":[]}', 200);
        }),
      );
      final device = Device();
      final c = PrayerController(
        newRepo(),
        device,
        Reminders(),
        prefs,
        clock: () => time,
      );
      addTearDown(c.dispose);
      expect(c.snapshot, isNull);
      await c.configure(
        gps: true,
        manualCity: 'Jeddah',
        manualCountry: 'Saudi Arabia',
        methodId: 4,
      );
      expect(device.asked, isTrue);
      expect(calls.first.path, '/v1/calendarByCity/2026/12');
      expect(calls.first.queryParameters['city'], 'Jeddah');
      expect(c.snapshot?.location, contains('Jeddah'));
      expect(c.issue, contains('الاحتياطية'));
      device.fail = false;
      await c.refresh();
      expect(device.asked, isFalse);
      expect(c.snapshot?.location, 'موقع الجهاز');
      expect(prefs.getString('prayer.cache'), isNot(contains('21.4858')));
      online = false;
      final restored = PrayerController(
        newRepo(),
        device,
        Reminders(),
        prefs,
        clock: () => time,
      );
      addTearDown(restored.dispose);
      expect(restored.snapshot?.cached, isTrue);
      await restored.refresh();
      expect(restored.snapshot?.cached, isTrue);
      expect(restored.snapshot?.times[Prayer.fajr], '05:37');
    },
  );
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
    await c.configure(
      gps: true,
      manualCity: '',
      manualCountry: '',
      methodId: 4,
    );
    await c.toggleReminders(true);
    expect(c.enabled, isTrue);
    expect(c.snapshot, isNotNull);
    await c.configure(
      gps: false,
      manualCity: '',
      manualCountry: '',
      methodId: 4,
    );
    expect(c.useGps, isFalse);
    expect(c.configured, isFalse);
    expect(c.snapshot, isNull);
    expect(c.enabled, isFalse);
    expect(notifier.clears, 1);
    expect(prefs.getBool('prayer.gps'), isFalse);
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
      await c.configure(
        gps: false,
        manualCity: 'Jeddah',
        manualCountry: 'Saudi Arabia',
        methodId: 4,
      );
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
