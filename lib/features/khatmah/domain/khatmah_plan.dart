import 'dart:math' as math;

import 'khatmah.dart';

/// توزيع القرآن على أيام الختمة وحساب التأخر.
///
/// المواضع كلها «إزاحة آية» من 0 إلى totalAyahs-1، فالبداية الافتراضية
/// الفاتحة ١ = 0، والنهاية بعد آخر آية = totalAyahs.
abstract final class KhatmahPlan {
  static const totalAyahs = 6236;

  /// يقسّم المتبقي على الأيام بالتساوي، وآخر يوم يأخذ الباقي.
  static List<KhatmahDay> distribute({
    required int startOffset,
    required int days,
  }) {
    if (days <= 0) return const [];
    final from = startOffset.clamp(0, totalAyahs);
    final remaining = totalAyahs - from;
    if (remaining <= 0) return const [];
    final perDay = (remaining / days).ceil();
    final rows = <KhatmahDay>[];
    var cursor = from;
    for (var day = 0; day < days && cursor < totalAyahs; day++) {
      final to = math.min(cursor + perDay, totalAyahs);
      rows.add(KhatmahDay(day: day, from: cursor, to: to));
      cursor = to;
    }
    return rows;
  }

  /// توزيع بمقدار يومي ثابت (ورد يومي بالآيات) حتى نهاية المصحف.
  static List<KhatmahDay> byDaily({
    required int startOffset,
    required int daily,
  }) {
    final from = startOffset.clamp(0, totalAyahs);
    if (daily <= 0 || from >= totalAyahs) return const [];
    final rows = <KhatmahDay>[];
    var cursor = from;
    var day = 0;
    while (cursor < totalAyahs) {
      final to = math.min(cursor + daily, totalAyahs);
      rows.add(KhatmahDay(day: day, from: cursor, to: to));
      cursor = to;
      day++;
    }
    return rows;
  }

  /// عدد أيام ورد يومي معيّن.
  static int daysForDaily({required int startOffset, required int daily}) =>
      byDaily(startOffset: startOffset, daily: daily).length;

  /// الأيام المنقضية منذ الإنشاء، بلا أيام التوقف.
  static int elapsedDays({
    required DateTime createdAt,
    required DateTime now,
    required int pausedDays,
    DateTime? pausedAt,
    int? days,
  }) {
    var elapsed = now.difference(createdAt).inDays - pausedDays;
    if (pausedAt != null) {
      // يوم التوقف الجاري لا يُحتسب.
      elapsed -= now.difference(pausedAt).inDays;
    }
    if (days != null) elapsed = math.min(elapsed, days);
    return math.max(elapsed, 0);
  }

  /// موضع اليوم الحالي في الجدول (0 = أول يوم).
  static KhatmahDay? dayFor(List<KhatmahDay> schedule, int elapsed) {
    if (schedule.isEmpty) return null;
    final index = elapsed.clamp(0, schedule.length - 1);
    return schedule[index];
  }

  /// الموضع المتوقع حسب الجدول بعد انقضاء الأيام.
  static int expectedOffset(List<KhatmahDay> schedule, int elapsed) {
    if (schedule.isEmpty) return 0;
    final day = dayFor(schedule, elapsed);
    return day?.to ?? schedule.last.to;
  }

  /// مقدار التأخر بالآيات (0 إذا لم تتأخر).
  static int lag({required int expected, required int current}) =>
      math.max(expected - current, 0);

  /// إعادة توزيع المتبقي على ما بقي من أيام، بموافقة المستخدم فقط.
  static List<KhatmahDay> redistribute({
    required List<KhatmahDay> schedule,
    required int elapsed,
    required int current,
  }) {
    final remainingDays = math.max(schedule.length - elapsed, 1);
    final start = math.max(current, schedule.isEmpty ? 0 : schedule.first.from);
    return distribute(startOffset: start, days: remainingDays);
  }

  /// نسبة الإنجاز 0..1 من بداية الختمة إلى نهايتها.
  static double ratio({required int current, required int start}) {
    final span = totalAyahs - start;
    if (span <= 0) return 1;
    return ((current - start) / span).clamp(0, 1);
  }
}
