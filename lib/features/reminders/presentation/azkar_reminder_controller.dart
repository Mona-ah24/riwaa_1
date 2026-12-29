import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/azkar_notifier.dart';

enum AzkarReminder {
  morning(100, 'أذكار الصباح', 7 * 60),
  evening(101, 'أذكار المساء', 16 * 60 + 30);

  const AzkarReminder(this.id, this.title, this.defaultMinutes);
  final int id, defaultMinutes;
  final String title;
  String get body => 'تذكير: حان الآن وقت قراءة $title';
  String get route => '/adhkar/counter?category=$name';
}

/// الموعد القادم بتوقيت الجهاز.
DateTime nextOccurrence(DateTime now, int minutes) {
  var at = DateTime(
    now.year,
    now.month,
    now.day,
    minutes ~/ 60,
    minutes % 60,
  );
  if (!at.isAfter(now)) {
    at = DateTime(
      now.year,
      now.month,
      now.day + 1,
      minutes ~/ 60,
      minutes % 60,
    );
  }
  return at;
}

class AzkarReminderController extends ChangeNotifier {
  AzkarReminderController(
    this._notifier,
    this._prefs, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    for (final kind in AzkarReminder.values) {
      _enabled[kind] =
          _prefs?.getBool('reminder.azkar.${kind.name}.enabled') ?? false;
      _minutes[kind] =
          _prefs?.getInt('reminder.azkar.${kind.name}.minutes') ??
          kind.defaultMinutes;
    }
  }

  static const blocked =
      'إذن الإشعارات مقفل، والتذكيرات ما بتشتغل بدونه. اسمحي للتطبيق من إعدادات الجوال.';
  static const inexact =
      'بدون إذن «المنبهات والتذكيرات» قد يتأخر التذكير عن وقته.';
  static const failed = 'تعذّر ضبط الإشعار. راجعي إعدادات الإشعارات.';

  final AzkarNotifier _notifier;
  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final _enabled = <AzkarReminder, bool>{};
  final _minutes = <AzkarReminder, int>{};
  bool busy = false;
  bool _disposed = false;
  String? note;

  bool get supported => _notifier.supported;
  bool enabled(AzkarReminder kind) => _enabled[kind]!;
  int minutes(AzkarReminder kind) => _minutes[kind]!;

  Future<void> setEnabled(AzkarReminder kind, bool value) => _run(() async {
    if (value) {
      if (!await _notifier.permitted(request: true)) {
        note = blocked;
        return;
      }
      final exact = await _notifier.exactAllowed(request: true);
      await _schedule(kind, exact);
      if (!exact) note = inexact;
    } else {
      await _notifier.cancel(kind.id);
    }
    _enabled[kind] = value;
    await _prefs?.setBool('reminder.azkar.${kind.name}.enabled', value);
  });

  Future<void> setTime(AzkarReminder kind, int value) => _run(() async {
    _minutes[kind] = value;
    await _prefs?.setInt('reminder.azkar.${kind.name}.minutes', value);
    if (enabled(kind)) await _reschedule([kind]);
  });

  /// عند فتح التطبيق: يعيد ضبط المفعّل منها دون طلب أي إذن.
  Future<void> sync() => _run(() async {
    final active = AzkarReminder.values.where(enabled).toList();
    if (active.isNotEmpty) await _reschedule(active);
  });

  Future<void> test() => _run(() async {
    if (!await _notifier.permitted(request: true)) {
      note = blocked;
      return;
    }
    await _notifier.showTest();
  });

  Future<void> _reschedule(List<AzkarReminder> kinds) async {
    if (!await _notifier.permitted(request: false)) {
      note = blocked;
      return;
    }
    final exact = await _notifier.exactAllowed(request: false);
    for (final kind in kinds) {
      await _schedule(kind, exact);
    }
    if (!exact) note = inexact;
  }

  Future<void> _schedule(AzkarReminder kind, bool exact) =>
      _notifier.scheduleDaily(
        kind.id,
        kind.body,
        nextOccurrence(_clock(), minutes(kind)),
        kind.route,
        exact: exact,
      );

  Future<void> _run(Future<void> Function() action) async {
    if (busy || !supported || _disposed) return;
    busy = true;
    note = null;
    _changed();
    try {
      await action();
    } catch (e) {
      debugPrint('Riwaa azkar reminder failed: ${e.runtimeType}');
      note = failed;
    } finally {
      busy = false;
      _changed();
    }
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
