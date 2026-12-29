import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer_times/domain/prayer_times_repository.dart';
import 'local_notifications.dart';

abstract interface class PrayerReminders {
  bool get supported;
  Future<bool> permitted({required bool request});
  Future<int> schedule(PrayerCalendar calendar, DateTime now);
  Future<void> clear();
}

class LocalPrayerReminders implements PrayerReminders {
  final _plugin = LocalNotifications.plugin;
  @override
  bool get supported => LocalNotifications.supported;

  @override
  Future<bool> permitted({required bool request}) =>
      LocalNotifications.permitted(request: request);

  /// يلغي تذكيرات الصلاة فقط (المعرّفات من 500)، لا تذكيرات الأذكار.
  @override
  Future<void> clear() async {
    if (!supported) return;
    await LocalNotifications.init();
    for (final request in await _plugin.pendingNotificationRequests()) {
      if (request.id >= 500) await _plugin.cancel(request.id);
    }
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
          // قناة جديدة: إعدادات القناة القديمة لا يمكن تغييرها.
          LocalNotifications.details(
            'riwaa_prayer_v2',
            'تذكيرات الصلاة',
            'مواعيد الصلاة المحسوبة لموقعك',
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
