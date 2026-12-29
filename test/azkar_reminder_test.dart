import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/core/notifications/azkar_notifier.dart';
import 'package:riwaa_app/features/reminders/presentation/azkar_reminder_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Notifier implements AzkarNotifier {
  bool allowed = true, exact = true;
  int tests = 0;
  final scheduled = <int, (DateTime, String, bool)>{};
  @override
  bool get supported => true;
  @override
  Future<bool> permitted({required bool request}) async => allowed;
  @override
  Future<bool> exactAllowed({required bool request}) async => exact;
  @override
  Future<void> scheduleDaily(
    int id,
    String body,
    DateTime first,
    String payload, {
    required bool exact,
  }) async {
    scheduled[id] = (first, payload, exact);
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }

  @override
  Future<void> showTest() async {
    tests++;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final now = DateTime(2026, 12, 29, 8);

  test('الموعد القادم اليوم أو غدًا', () {
    expect(nextOccurrence(now, 16 * 60 + 30), DateTime(2026, 12, 29, 16, 30));
    expect(nextOccurrence(now, 7 * 60), DateTime(2026, 12, 30, 7));
  });

  test('التفعيل وتغيير الوقت يُحفظان ويُعاد ضبطهما', () async {
    final prefs = await SharedPreferences.getInstance();
    final notifier = _Notifier();
    final c = AzkarReminderController(notifier, prefs, clock: () => now);
    addTearDown(c.dispose);
    expect(c.enabled(AzkarReminder.morning), isFalse);
    expect(c.minutes(AzkarReminder.morning), 420);
    expect(c.minutes(AzkarReminder.evening), 990);

    await c.setEnabled(AzkarReminder.evening, true);
    expect(
      notifier.scheduled[101]?.$2,
      '/adhkar/counter?category=evening',
    );
    await c.setTime(AzkarReminder.evening, 17 * 60);
    expect(notifier.scheduled[101]?.$1, DateTime(2026, 12, 29, 17));

    notifier.scheduled.clear();
    final restored = AzkarReminderController(notifier, prefs, clock: () => now);
    addTearDown(restored.dispose);
    expect(restored.enabled(AzkarReminder.evening), isTrue);
    expect(restored.minutes(AzkarReminder.evening), 17 * 60);
    await restored.sync();
    expect(notifier.scheduled.keys, [101]);

    await restored.setEnabled(AzkarReminder.evening, false);
    expect(notifier.scheduled, isEmpty);
  });

  test('رفض الإذن يمنع التفعيل ويشرح السبب', () async {
    final notifier = _Notifier()..allowed = false;
    final c = AzkarReminderController(notifier, null, clock: () => now);
    addTearDown(c.dispose);
    await c.setEnabled(AzkarReminder.morning, true);
    expect(c.enabled(AzkarReminder.morning), isFalse);
    expect(c.note, AzkarReminderController.blocked);
    await c.test();
    expect(notifier.tests, 0);
  });

  test('بلا إذن المنبه الدقيق يبقى التذكير تقريبيًا', () async {
    final notifier = _Notifier()..exact = false;
    final c = AzkarReminderController(notifier, null, clock: () => now);
    addTearDown(c.dispose);
    await c.setEnabled(AzkarReminder.morning, true);
    expect(c.enabled(AzkarReminder.morning), isTrue);
    expect(notifier.scheduled[100]?.$3, isFalse);
    expect(c.note, AzkarReminderController.inexact);
  });
}
