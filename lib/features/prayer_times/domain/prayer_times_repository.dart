import 'package:timezone/timezone.dart' as tz;

enum Prayer { fajr, dhuhr, asr, maghrib, isha }

const prayerLabels = {
  Prayer.fajr: 'الفجر',
  Prayer.dhuhr: 'الظهر',
  Prayer.asr: 'العصر',
  Prayer.maghrib: 'المغرب',
  Prayer.isha: 'العشاء',
};
const prayerMethods = {
  0: 'تلقائي حسب AlAdhan',
  4: 'جامعة أم القرى، مكة',
  3: 'رابطة العالم الإسلامي',
  5: 'الهيئة المصرية العامة للمساحة',
  2: 'أمريكا الشمالية (ISNA)',
  1: 'جامعة العلوم الإسلامية، كراتشي',
};

class PrayerPlace {
  const PrayerPlace.city(this.latitude, this.longitude, {this.name})
    : gps = false;
  const PrayerPlace.gps(this.latitude, this.longitude, {this.name})
    : gps = true;
  final double latitude, longitude;
  final String? name;
  final bool gps;
  String get label => name ?? 'موقع الجهاز';
}

String dateKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
String prayerClock(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

class PrayerDay {
  const PrayerDay(this.date, this.hijriDate, this.times, this.sunrise);
  final String date, hijriDate;
  final Map<Prayer, DateTime> times;
  final DateTime sunrise;

  Map<String, dynamic> toJson() => {
    'date': date,
    'hijri': hijriDate,
    'sunrise': sunrise.toUtc().toIso8601String(),
    'times': [
      for (final p in Prayer.values) times[p]!.toUtc().toIso8601String(),
    ],
  };
  factory PrayerDay.fromJson(Map<String, dynamic> x) =>
      PrayerDay(x['date'] as String, x['hijri'] as String, {
        for (final p in Prayer.values)
          p: DateTime.parse((x['times'] as List)[p.index] as String),
      }, DateTime.parse(x['sunrise'] as String));
}

class PrayerOccurrence {
  const PrayerOccurrence(this.prayer, this.at);
  final Prayer prayer;
  final DateTime at;
}

class PrayerSnapshot {
  const PrayerSnapshot({
    required this.location,
    required this.gregorianDate,
    required this.hijriDate,
    required this.times,
    required this.zone,
    required this.method,
    this.sunrise,
    this.nextPrayer,
    this.nextTime,
    this.countdown,
    this.isTomorrow = false,
    this.cached = false,
  });
  final String location, gregorianDate, hijriDate, zone, method;
  final Map<Prayer, String> times;
  final String? sunrise, nextTime, countdown;
  final Prayer? nextPrayer;
  final bool isTomorrow, cached;
}

class PrayerCalendar {
  const PrayerCalendar({
    required this.zone,
    required this.method,
    required this.days,
    required this.fetchedAt,
  });
  final String zone, method;
  final List<PrayerDay> days;
  final DateTime fetchedAt;
  DateTime localTime(DateTime d) => tz.TZDateTime.from(d, tz.getLocation(zone));
  Iterable<PrayerOccurrence> future(
    DateTime now, {
    Duration window = const Duration(days: 7),
  }) sync* {
    final end = now.add(window);
    for (final d in days) {
      for (final p in Prayer.values) {
        final t = d.times[p]!;
        if (t.isAfter(now) && t.isBefore(end)) yield PrayerOccurrence(p, t);
      }
    }
  }

  /// الوقت الفعلي المتبقي للصلاة التالية، ولو كانت فجر الغد.
  Duration? timeLeft(DateTime now) =>
      future(now).firstOrNull?.at.difference(now);

  PrayerSnapshot? snapshot(String label, DateTime now, {bool cached = false}) {
    final today = dateKey(localTime(now));
    final day = days.where((v) => v.date == today).firstOrNull;
    if (day == null) return null;
    final next = future(now).firstOrNull;
    final nextLocal = next == null ? null : localTime(next.at);
    final left = next?.at.difference(now);
    final countdown = left == null
        ? null
        : '${left.inHours.toString().padLeft(2, '0')}:${(left.inMinutes % 60).toString().padLeft(2, '0')}';
    return PrayerSnapshot(
      location: label,
      gregorianDate: day.date,
      hijriDate: day.hijriDate,
      zone: zone,
      method: method,
      times: {
        for (final p in Prayer.values) p: prayerClock(localTime(day.times[p]!)),
      },
      sunrise: prayerClock(localTime(day.sunrise)),
      nextPrayer: next?.prayer,
      nextTime: nextLocal == null ? null : prayerClock(nextLocal),
      countdown: countdown,
      isTomorrow: nextLocal != null && dateKey(nextLocal) != today,
      cached: cached,
    );
  }

  Map<String, dynamic> toJson() => {
    'zone': zone,
    'method': method,
    'fetchedAt': fetchedAt.toUtc().toIso8601String(),
    'days': days.map((d) => d.toJson()).toList(),
  };
  factory PrayerCalendar.fromJson(Map<String, dynamic> x) => PrayerCalendar(
    zone: x['zone'] as String,
    method: x['method'] as String,
    fetchedAt: DateTime.parse(x['fetchedAt'] as String),
    days: [
      for (final d in x['days'] as List)
        PrayerDay.fromJson(d as Map<String, dynamic>),
    ],
  );
}

abstract interface class PrayerTimesRepository {
  Future<PrayerCalendar> load(PrayerPlace place, int method, DateTime now);
  void close();
}

enum LocationFailure { denied, serviceOff, noFix }

class LocationIssue implements Exception {
  const LocationIssue(this.kind);
  final LocationFailure kind;
  String get message => switch (kind) {
    LocationFailure.denied =>
      'إذن الموقع مقفل. افتحي إعدادات الجوال واسمحي للتطبيق بالموقع، أو اختاري مدينتك من القائمة.',
    LocationFailure.serviceOff =>
      'خدمة الموقع مقفلة على الجوال. شغّليها أو اختاري مدينتك من القائمة.',
    LocationFailure.noFix =>
      'ما قدرنا نحدد موقعك الآن. اختاري مدينتك من القائمة.',
  };
}

/// فشل الاتصال بخدمة المواقيت. [reason] للسجل فقط ولا يحوي إحداثيات.
class PrayerFetchException implements Exception {
  const PrayerFetchException(this.reason);
  final String reason;
}

abstract interface class DevicePrayerLocation {
  Future<PrayerPlace> locate({required bool askPermission});
}
