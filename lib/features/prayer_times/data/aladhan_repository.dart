import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;

import '../domain/prayer_times_repository.dart';

class AlAdhanRepository implements PrayerTimesRepository {
  AlAdhanRepository([
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  ]) : _http = client ?? http.Client();
  final http.Client _http;
  final Duration timeout;
  static const keys = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  static Uri uri(PrayerPlace place, int method, DateTime month) => Uri.https(
    'api.aladhan.com',
    '/v1/calendar/${month.year}/${month.month}',
    {
      'iso8601': 'true',
      if (method != 0) 'method': '$method',
      'latitude': place.latitude.toStringAsFixed(4),
      'longitude': place.longitude.toStringAsFixed(4),
    },
  );

  /// يزيل لاحقة فرق التوقيت مثل «05:24 (+03)».
  static String cleanTiming(String raw) =>
      raw.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '').trim();

  /// يقبل صيغة ISO بفرق توقيت، أو الساعة المحلية «HH:mm».
  static DateTime parseTiming(String raw, String date, tz.Location zone) {
    final text = cleanTiming(raw);
    final clock = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text);
    if (clock != null) {
      final day = DateTime.parse(date);
      final local = tz.TZDateTime(
        zone,
        day.year,
        day.month,
        day.day,
        int.parse(clock[1]!),
        int.parse(clock[2]!),
      );
      return DateTime.fromMillisecondsSinceEpoch(
        local.millisecondsSinceEpoch,
        isUtc: true,
      );
    }
    if (!RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(text)) {
      throw const FormatException('Missing timezone offset');
    }
    final value = DateTime.parse(text);
    if (dateKey(tz.TZDateTime.from(value, zone)) != date) {
      throw const FormatException('Prayer date mismatch');
    }
    return value;
  }

  /// مهلة لكل طلب وإعادة محاولة واحدة.
  Future<http.Response> _get(Uri url) async {
    var reason = '';
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        final reply = await _http.get(url).timeout(timeout);
        if (reply.statusCode == 200) return reply;
        reason = 'HTTP ${reply.statusCode}';
      } on TimeoutException {
        reason = 'timeout after ${timeout.inMilliseconds} ms';
      } catch (e) {
        // لا نطبع نص الخطأ لأنه يحوي الرابط والإحداثيات.
        reason = 'connection error (${e.runtimeType})';
      }
      debugPrint('Riwaa prayer fetch attempt $attempt failed: $reason');
    }
    throw PrayerFetchException(reason);
  }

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
      months.map((month) => _get(uri(place, method, month))),
    );
    String? zone, methodLabel;
    final days = <PrayerDay>[];
    for (final reply in replies) {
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
        DateTime read(String key) =>
            parseTiming(times[key] as String, date, local);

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
