import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;

import '../domain/prayer_times_repository.dart';

class AlAdhanRepository implements PrayerTimesRepository {
  AlAdhanRepository([http.Client? client]) : _http = client ?? http.Client();
  final http.Client _http;
  static const keys = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  static Uri uri(PrayerPlace place, int method, DateTime month) => Uri.https(
    'api.aladhan.com',
    '/v1/${place.gps ? 'calendar' : 'calendarByCity'}/${month.year}/${month.month}',
    {
      'iso8601': 'true',
      if (method != 0) 'method': '$method',
      if (place.gps) ...{
        'latitude': place.latitude!.toStringAsFixed(4),
        'longitude': place.longitude!.toStringAsFixed(4),
      } else ...{
        'city': place.city!,
        'country': place.country!,
      },
    },
  );

  @override
  Future<PrayerCalendar> load(
    PrayerPlace place,
    int method,
    DateTime now,
  ) async {
    final utc = now.toUtc();
    final edge = [
      utc,
      utc.subtract(const Duration(days: 1)),
      utc.add(const Duration(days: 8)),
    ];
    final months = {
      for (final d in edge) DateTime.utc(d.year, d.month),
    }.toList()..sort();
    final replies = await Future.wait(
      months.map(
        (month) => _http
            .get(uri(place, method, month))
            .timeout(const Duration(seconds: 14)),
      ),
    );
    String? zone, methodLabel;
    final days = <PrayerDay>[];
    for (final reply in replies) {
      if (reply.statusCode != 200) throw const FormatException('AlAdhan HTTP');
      final raw =
          jsonDecode(utf8.decode(reply.bodyBytes)) as Map<String, dynamic>;
      if (raw['code'] != 200) throw const FormatException('AlAdhan status');
      for (final day in raw['data'] as List) {
        final meta = day['meta'];
        final serviceZone = meta['timezone'] as String;
        final name = meta['method']['name'] as String;
        zone ??= serviceZone;
        methodLabel ??= name;
        if (zone != serviceZone || methodLabel != name) {
          throw const FormatException('Inconsistent prayer calendar');
        }
        if (method != 0 && meta['method']['id'] != method) {
          throw const FormatException('Unexpected method');
        }
        final local = tz.getLocation(serviceZone);
        final date = (day['date']['gregorian']['date'] as String)
            .split('-')
            .reversed
            .join('-');
        final times = day['timings'];
        DateTime read(String key) {
          final iso = times[key] as String;
          if (!RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(iso)) {
            throw const FormatException('Missing timezone offset');
          }
          final value = DateTime.parse(iso);
          if (dateKey(tz.TZDateTime.from(value, local)) != date) {
            throw const FormatException('Prayer date mismatch');
          }
          return value;
        }

        days.add(
          PrayerDay(date, day['date']['hijri']['date'] as String, {
            for (final p in Prayer.values) p: read(keys[p.index]),
          }, read('Sunrise')),
        );
      }
    }
    days.sort((a, b) => a.date.compareTo(b.date));
    if (zone == null || days.isEmpty) {
      throw const FormatException('Empty prayer calendar');
    }
    if (days.map((x) => x.date).toSet().length != days.length) {
      throw const FormatException('Duplicate days');
    }
    final calendar = PrayerCalendar(
      zone: zone,
      method: methodLabel!,
      days: List.unmodifiable(days),
      fetchedAt: now,
    );
    if (calendar.snapshot(place.label, now) == null) {
      throw const FormatException('Missing today');
    }
    return calendar;
  }

  @override
  void close() => _http.close();
}
