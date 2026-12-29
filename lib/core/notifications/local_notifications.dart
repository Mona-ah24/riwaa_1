import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// تهيئة واحدة مشتركة: إعادة التهيئة من مكان آخر تلغي مستقبِل الضغط.
abstract final class LocalNotifications {
  static final plugin = FlutterLocalNotificationsPlugin();

  /// مسار الشاشة المطلوبة من آخر إشعار ضُغط عليه.
  static final tapped = ValueNotifier<String?>(null);
  static Future<void>? _ready;

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> init() => _ready ??= _initialize();

  static Future<void> _initialize() async {
    try {
      final ok = await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('ic_riwaa_notification'),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _open(response.payload),
      );
      if (ok != true) throw StateError('Notifications unavailable');
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _open(launch!.notificationResponse?.payload);
      }
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  static void _open(String? payload) {
    if (payload == null) return;
    tapped.value = null;
    tapped.value = payload;
  }

  static AndroidFlutterLocalNotificationsPlugin? get android => plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static Future<bool> permitted({required bool request}) async {
    if (!supported) return false;
    await init();
    final platform = android;
    if (platform == null) return false;
    if (await platform.areNotificationsEnabled() == true) return true;
    return request && await platform.requestNotificationsPermission() == true;
  }

  /// أهمية عالية بصوت النظام الافتراضي واهتزاز.
  static NotificationDetails details(
    String channelId,
    String name,
    String description,
  ) => NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      name,
      channelDescription: description,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    ),
  );
}
