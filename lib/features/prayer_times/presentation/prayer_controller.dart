import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/prayer_reminders.dart';
import '../domain/prayer_times_repository.dart';

class PrayerController extends ChangeNotifier {
  PrayerController(
    this._repo,
    this._device,
    this._notifier,
    this._prefs, {
    DateTime Function()? clock,
    bool? initialReminders,
    Future<void> Function(bool)? saveReminders,
  }) : _clock = clock ?? DateTime.now,
       _saveReminders = saveReminders {
    city = _prefs?.getString('prayer.city') ?? '';
    country = _prefs?.getString('prayer.country') ?? '';
    useGps = _prefs?.getBool('prayer.gps') ?? false;
    final storedMethod = _prefs?.getInt('prayer.method') ?? 0;
    method = prayerMethods.containsKey(storedMethod) ? storedMethod : 0;
    enabled = initialReminders ?? false;
    _readCache();
  }
  final PrayerTimesRepository _repo;
  final DevicePrayerLocation _device;
  final PrayerReminders _notifier;
  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final Future<void> Function(bool)? _saveReminders;
  late String city, country;
  late bool useGps, enabled;
  late int method;
  bool busy = false;
  bool _cached = false, _disposed = false;
  Timer? _timer;
  PrayerCalendar? _calendar;
  String? _label;
  PrayerPlace? _lastPlace;
  String? issue, reminderNote;
  bool get reminderSupported => _notifier.supported;
  bool get hasCity => city.isNotEmpty && country.isNotEmpty;
  bool get configured => useGps || hasCity;
  String get _key => jsonEncode([useGps, city, country, method]);
  DateTime? _lastAttempt;
  PrayerSnapshot? get snapshot => _calendar != null && _label != null
      ? _calendar!.snapshot(
          _cached && _label == 'موقع الجهاز' ? 'آخر موقع محسوب' : _label!,
          _clock(),
          cached: _cached,
        )
      : null;

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 30), (_) {
      _changed();
      if (configured && (snapshot == null || snapshot!.nextPrayer == null)) {
        resume();
      }
    });
    resume();
  }

  void resume() {
    if (!configured || busy || _disposed) return;
    final last = _lastAttempt;
    if (last != null &&
        _clock().difference(last) < const Duration(minutes: 20)) {
      return;
    }
    if (useGps ||
        _calendar == null ||
        _clock().difference(_calendar!.fetchedAt) > const Duration(hours: 6)) {
      unawaited(refresh());
    } else {
      _changed();
    }
  }

  void _readCache() {
    final value = _prefs?.getString('prayer.cache');
    if (value == null) return;
    try {
      final x = jsonDecode(value) as Map<String, dynamic>;
      if (x['key'] != _key) return;
      final calendar = PrayerCalendar.fromJson(
        x['calendar'] as Map<String, dynamic>,
      );
      final label = x['label'] as String;
      if (calendar.snapshot(label, _clock()) == null) return;
      _calendar = calendar;
      _label = label;
      _cached = true;
    } catch (_) {
      /* Obsolete or invalid cache is ignored. */
    }
  }

  Future<void> configure({
    required bool gps,
    required String manualCity,
    required String manualCountry,
    required int methodId,
  }) async {
    if (busy || _disposed) return;
    final old = _key;
    useGps = gps;
    city = manualCity.trim();
    country = manualCountry.trim();
    method = prayerMethods.containsKey(methodId) ? methodId : 0;
    final changed = _key != old;
    if (changed) {
      _calendar = null;
      _cached = false;
      _label = null;
      _lastPlace = null;
    }
    if (!configured) {
      // GPS consent can be withdrawn without choosing a city.
      busy = true;
      issue = null;
      _changed();
      try {
        if (enabled) {
          enabled = false;
          await _safeClear();
          await _saveReminders?.call(false);
        }
        await _prefs?.setBool('prayer.gps', false);
        await _prefs?.remove('prayer.city');
        await _prefs?.remove('prayer.country');
        await _prefs?.setInt('prayer.method', method);
        await _prefs?.remove('prayer.cache');
      } catch (_) {
        issue = 'تعذّر حفظ إعدادات الموقع. حاولي مرة أخرى.';
      } finally {
        busy = false;
        _changed();
      }
      return;
    }
    await refresh(
      askPermission: gps,
      saveSettings: true,
      placeChanged: changed,
    );
  }

  Future<void> refresh({
    bool askPermission = false,
    bool saveSettings = false,
    bool placeChanged = false,
  }) async {
    if (busy || !configured || _disposed) return;
    busy = true;
    issue = null;
    _lastAttempt = _clock();
    _changed();
    var uncertainPlace = false;
    try {
      if (saveSettings && _prefs != null) {
        await _prefs.setString('prayer.city', city);
        await _prefs.setString('prayer.country', country);
        await _prefs.setBool('prayer.gps', useGps);
        await _prefs.setInt('prayer.method', method);
      }
      if (placeChanged && enabled) await _safeClear();
      PrayerPlace? place;
      if (useGps) {
        try {
          place = await _device.locate(askPermission: askPermission);
        } on LocationIssue catch (e) {
          issue = e.message;
          if (hasCity) {
            issue = '${e.message} تُستخدم المدينة الاحتياطية.';
          } else {
            uncertainPlace = true;
            rethrow;
          }
        }
      }
      place ??= PrayerPlace.city(city, country);
      // Never let an unverified relocation keep sending reminders for a prior
      // location. Keep only a readable, clearly labeled cache on failure.
      if (_calendar != null) {
        final last = _lastPlace;
        final wasGps = _label == 'موقع الجهاز';
        uncertainPlace =
            place.gps != wasGps ||
            (place.gps &&
                (last == null ||
                    !last.gps ||
                    (place.latitude! - last.latitude!).abs() > 0.02 ||
                    (place.longitude! - last.longitude!).abs() > 0.02));
      }
      final calendar = await _repo.load(place, method, _clock());
      if (_disposed) return;
      _label = place.label;
      _lastPlace = place;
      _calendar = calendar;
      _cached = false;
      await _prefs?.setString(
        'prayer.cache',
        jsonEncode({
          'key': _key,
          'label': _label,
          'calendar': calendar.toJson(),
        }),
      );
      if (enabled) await _arm(requestPermission: false);
    } on LocationIssue catch (e) {
      issue = e.message;
      _cached = _calendar != null;
      if (uncertainPlace && enabled) {
        await _safeClear();
        reminderNote = 'توقفت الجدولة إلى أن يتأكد الموقع.';
      }
    } catch (_) {
      _cached = _calendar != null;
      issue = issue == null
          ? 'تعذّر تحميل المواقيت. تأكدي من الاتصال أو من اسم المدينة والدولة.'
          : '$issue تعذّر تحميل المواقيت.';
      if (enabled && uncertainPlace) {
        await _safeClear();
        reminderNote = 'توقفت الجدولة إلى أن تُحدّث المواقيت للموقع الحالي.';
      } else if (enabled && _calendar == null) {
        reminderNote = 'لا توجد مواقيت متاحة للجدولة.';
      }
    } finally {
      busy = false;
      _changed();
    }
  }

  Future<void> toggleReminders(bool value) async {
    if (busy || !reminderSupported || _disposed) return;
    busy = true;
    reminderNote = null;
    _changed();
    try {
      if (!value) {
        enabled = false;
        await _safeClear();
        await _saveReminders?.call(false);
      } else if (_calendar == null ||
          snapshot == null ||
          (useGps && _cached && issue != null)) {
        reminderNote = 'حدّثي مواقيت الموقع قبل تشغيل التذكيرات.';
      } else {
        enabled = await _arm(requestPermission: true);
        await _saveReminders?.call(enabled);
      }
    } catch (_) {
      reminderNote = 'تعذّر تغيير إعداد التذكيرات.';
    } finally {
      busy = false;
      _changed();
    }
  }

  Future<bool> _arm({required bool requestPermission}) async {
    try {
      if (!await _notifier.permitted(request: requestPermission)) {
        reminderNote = 'اسمحي بالإشعارات من إعدادات الجهاز.';
        return false;
      }
      final count = await _notifier.schedule(_calendar!, _clock());
      reminderNote = count == 0
          ? 'لا توجد مواقيت قادمة للجدولة.'
          : 'جُدولت المواقيت المتاحة للأيام السبعة القادمة. قد يؤخرها Android قليلًا.';
      return count > 0;
    } catch (_) {
      reminderNote = 'تعذّرت الجدولة. راجعي إعدادات الإشعارات على الجهاز.';
      return false;
    }
  }

  Future<void> _safeClear() async {
    try {
      await _notifier.clear();
    } catch (_) {
      reminderNote =
          'تعذّر إلغاء التذكيرات. راجعي إعدادات الإشعارات على الجهاز.';
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _repo.close();
    super.dispose();
  }
}
