typedef Entry = ({String type, int value, String day});

String dayKey(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// المجاميع من يوم [from] إلى [now] شاملًا. بلا from: كل السجل.
Map<String, int> totals(Iterable<Entry> log, DateTime now, {DateTime? from}) {
  final start = from == null ? '' : dayKey(from), end = dayKey(now);
  final sum = {'surah': 0, 'ayah': 0, 'dhikr': 0, 'tasbeeh': 0};
  for (final e in log) {
    if (e.day.compareTo(start) < 0 || e.day.compareTo(end) > 0) continue;
    sum[e.type] = (sum[e.type] ?? 0) + e.value;
  }
  return sum;
}

/// الأسبوع يبدأ السبت.
DateTime weekStart(DateTime now) =>
    DateTime(now.year, now.month, now.day - (now.weekday + 1) % 7);
