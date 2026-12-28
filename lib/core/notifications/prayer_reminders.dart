import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer_times/domain/prayer_times_repository.dart';

abstract interface class PrayerReminders {
  bool get supported;
  Future<bool> permitted({required bool request});
  Future<int> schedule(PrayerCalendar calendar, DateTime now);
  Future<void> clear();
}

class LocalPrayerReminders implements PrayerReminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  Future<void> _init() => _ready ??= _initialize();
  Future<void> _initialize() async {
    try {
      final ok = await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('ic_riwaa_notification'),
        ),
      );
      if (ok != true) throw StateError('Notifications unavailable');
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  @override
  Future<bool> permitted({required bool request}) async {
    if (!supported) return false;
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    if (await android.areNotificationsEnabled() == true) return true;
    return request && await android.requestNotificationsPermission() == true;
  }

  @override
  Future<void> clear() async {
    if (!supported) return;
    await _init();
    await _plugin.cancelAll();
  }

  @override
  Future<int> schedule(PrayerCalendar calendar, DateTime now) async {
    if (!supported) return 0;
    await clear();
    final zone = tz.getLocation(calendar.zone);
    var id = 500;
    try {
      for (final prayer in calendar.future(
        now.add(const Duration(seconds: 8)),
      )) {
        await _plugin.zonedSchedule(
          id++,
          'تذكير الصلاة · رِواء',
          'حان وقت صلاة ${prayerLabels[prayer.prayer]}.',
          tz.TZDateTime.from(prayer.at, zone),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'riwaa_prayer',
              'تذكيرات الصلاة',
              channelDescription: 'مواعيد الصلاة المحسوبة لموقعك',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      return id - 500;
    } catch (_) {
      await clear();
      rethrow;
    }
  }
}
