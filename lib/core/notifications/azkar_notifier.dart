import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'local_notifications.dart';

abstract interface class AzkarNotifier {
  bool get supported;
  Future<bool> permitted({required bool request});
  Future<bool> exactAllowed({required bool request});
  Future<void> scheduleDaily(
    int id,
    String body,
    DateTime first,
    String payload, {
    required bool exact,
  });
  Future<void> cancel(int id);
  Future<void> showTest();
}

class LocalAzkarNotifier implements AzkarNotifier {
  static const _title = 'رِواء';

  NotificationDetails get _details => LocalNotifications.details(
    'riwaa_azkar',
    'تذكيرات الأذكار',
    'تذكير يومي بأذكار الصباح والمساء',
  );

  @override
  bool get supported => LocalNotifications.supported;

  @override
  Future<bool> permitted({required bool request}) =>
      LocalNotifications.permitted(request: request);

  @override
  Future<bool> exactAllowed({required bool request}) async {
    await LocalNotifications.init();
    final android = LocalNotifications.android;
    if (android == null) return false;
    if (await android.canScheduleExactNotifications() == true) return true;
    if (!request) return false;
    await android.requestExactAlarmsPermission();
    return await android.canScheduleExactNotifications() == true;
  }

  @override
  Future<void> scheduleDaily(
    int id,
    String body,
    DateTime first,
    String payload, {
    required bool exact,
  }) async {
    await LocalNotifications.init();
    await LocalNotifications.plugin.zonedSchedule(
      id,
      _title,
      body,
      // يُعاد الضبط عند كل فتح، فيتبع تغيّر توقيت الجهاز.
      tz.TZDateTime.from(first, tz.UTC),
      _details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await LocalNotifications.init();
    await LocalNotifications.plugin.cancel(id);
  }

  @override
  Future<void> showTest() async {
    await LocalNotifications.init();
    await LocalNotifications.plugin.show(
      102,
      _title,
      'هذا إشعار تجريبي للتأكد من الصوت والاهتزاز.',
      _details,
    );
  }
}
