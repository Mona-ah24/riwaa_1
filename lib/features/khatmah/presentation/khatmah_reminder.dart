import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/notifications/local_notifications.dart';

/// تذكير يومي واحد يجمع الختمات النشطة.
abstract interface class KhatmahReminder {
  Future<void> sync({required int? minute, required String body});
}

class LocalKhatmahReminder implements KhatmahReminder {
  static const id = 900;

  @override
  Future<void> sync({required int? minute, required String body}) async {
    final plugin = LocalNotifications.plugin;
    await plugin.cancel(id);
    if (minute == null || !LocalNotifications.supported) return;
    if (!await LocalNotifications.permitted(request: true)) return;
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minute ~/ 60,
      minute % 60,
    );
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    await plugin.zonedSchedule(
      id,
      'ختمتي · رِواء',
      body,
      at,
      LocalNotifications.details(
        'riwaa_khatmah',
        'تذكير الختمة',
        'تذكير يومي بواحد أو أكثر من الختمات النشطة',
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}

class SilentKhatmahReminder implements KhatmahReminder {
  const SilentKhatmahReminder();
  @override
  Future<void> sync({required int? minute, required String body}) async {}
}
