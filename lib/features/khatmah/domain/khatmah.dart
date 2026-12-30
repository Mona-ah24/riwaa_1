enum KhatmahType {
  reading('قراءة'),
  listening('استماع');

  const KhatmahType(this.label);
  final String label;

  static KhatmahType byName(String name) =>
      values.where((t) => t.name == name).firstOrNull ?? reading;
}

enum KhatmahStatus {
  active('نشطة'),
  paused('متوقفة'),
  completed('مكتملة');

  const KhatmahStatus(this.label);
  final String label;

  static KhatmahStatus byName(String name) =>
      values.where((s) => s.name == name).firstOrNull ?? active;
}

class Khatmah {
  const Khatmah({
    required this.id,
    required this.name,
    required this.type,
    required this.startSurah,
    required this.startAyah,
    required this.createdAt,
    this.days,
    this.status = KhatmahStatus.active,
    this.pausedDays = 0,
    this.completedAt,
    this.pausedAt,
    this.reminderEnabled = false,
    this.reminderMinute = 300,
  });

  final int id;
  final String name;
  final KhatmahType type;
  final int startSurah;
  final int startAyah;
  final DateTime createdAt;

  /// مدة اختيارية بالأيام. null = ختمة مفتوحة بلا جدول.
  final int? days;
  final KhatmahStatus status;

  /// أيام التوقف، لا تُحتسب في المدة.
  final int pausedDays;
  final DateTime? completedAt;
  final DateTime? pausedAt;
  final bool reminderEnabled;

  /// وقت التذكير اليومي بالدقائق من منتصف الليل.
  final int reminderMinute;

  bool get openEnded => days == null;
}

/// يوم واحد من جدول الختمة، بموضع آية البداية والنهاية.
class KhatmahDay {
  const KhatmahDay({required this.day, required this.from, required this.to});

  final int day;
  final int from;
  final int to;

  int get length => to - from;
}

/// سطر من سجل التقدم.
class KhatmahProgressEntry {
  const KhatmahProgressEntry({
    required this.surah,
    required this.ayah,
    required this.offset,
    required this.source,
    required this.updatedAt,
  });

  final int surah;
  final int ayah;
  final int offset;
  final String source;
  final DateTime updatedAt;
}
