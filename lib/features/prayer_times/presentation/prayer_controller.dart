import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/prayer_reminders.dart';
import '../domain/city.dart';
import '../domain/prayer_times_repository.dart';

class PrayerController extends ChangeNotifier {
  PrayerController(
    this._repo,
    this._device,
    this._notifier,
    this._prefs, {
    this.cities = const [],
    DateTime Function()? clock,
    bool? initialReminders,
    Future<void> Function(bool)? saveReminders,
  }) : _clock = clock ?? DateTime.now,
       _saveReminders = saveReminders {
    // الإصدار السابق كان يحفظ prayer.gps دون مصدر أو إحداثيات.
    source =
        _prefs?.getString('prayer.source') ??
        ((_prefs?.getBool('prayer.gps') ?? false) ? 'gps' : '');
    final cityId = _prefs?.getString('prayer.cityId');
    city = cities.where((x) => x.id == cityId).firstOrNull;
    _lat = _prefs?.getDouble('prayer.lat');
    _lng = _prefs?.getDouble('prayer.lng');
    final storedMethod = _prefs?.getInt('prayer.method') ?? 0;
    method = prayerMethods.containsKey(storedMethod) ? storedMethod : 0;
    enabled = initialReminders ?? false;
    _readCache();
  }
  static const networkMessage =
      'تعذّر الاتصال لجلب المواقيت، تأكدي من النت وجرّبي مرة ثانية';
  final PrayerTimesRepository _repo;
  final DevicePrayerLocation _device;
  final PrayerReminders _notifier;
  final SharedPreferences? _prefs;
  final List<City> cities;
  final DateTime Function() _clock;
  final Future<void> Function(bool)? _saveReminders;

  /// 'gps' أو 'city'، وفارغ إذا لم يُحدّد موقع.
  late String source;
  City? city;
  double? _lat, _lng;
  late bool enabled;
  late int method;
  bool busy = false;
  bool fetchFailed = false;
  LocationFailure? locationFailure;
  bool _cached = false, _disposed = false;
  Timer? _timer;
  PrayerCalendar? _calendar;
  String? _label;
  String? issue, reminderNote;
  bool get reminderSupported => _notifier.supported;
  bool get useGps => source == 'gps';
  bool get configured => source.isNotEmpty;
  DateTime? get lastUpdated => _calendar?.fetchedAt;
  Duration? get timeLeft => _calendar?.timeLeft(_clock());

  /// طريقة الحساب الفعلية: عند «تلقائي» نختار طريقة البلد، لأن اختيار
  /// AlAdhan التلقائي يجرّ المنطقة الخليجية إلى عشاء بعد المغرب بتسعين دقيقة،
  /// وهو يخالف مواقيت مساجد اليمن بفارق واضح.
  int get resolvedMethod {
    if (method != 0) return method;
    final country =
        city?.countryCode ??
        (_lat == null || _lng == null
            ? null
            : nearestCity(cities, _lat!, _lng!)?.countryCode);
    return switch (country) {
      'YE' => 3, // رابطة العالم الإسلامي
      'SA' => 4, // جامعة أم القرى
      'EG' => 5, // الهيئة المصرية
      _ => 0,
    };
  }

  /// يعيد رسم المواقيت عند حلول صلاة أو يوم جديد، دون طلب من الشبكة.
  void refreshDisplay() => _changed();
  // إحداثيات مقرّبة: لا حاجة للدقة هنا، وتكفي لتمييز جدول كل موقع.
  String get _key => jsonEncode([
    source,
    city?.id,
    _lat?.toStringAsFixed(1),
    _lng?.toStringAsFixed(1),
    resolvedMethod,
  ]);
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
    // ينقل التذكيرات المجدولة سابقًا إلى القناة الحالية.
    if (enabled && _calendar != null && !busy) unawaited(_rearm());
  }

  Future<void> _rearm() async {
    await _arm(requestPermission: false);
    _changed();
  }

  void resume() {
    if (!configured || busy || _disposed) return;
    final last = _lastAttempt;
    if (last != null &&
        _clock().difference(last) < const Duration(minutes: 20)) {
      return;
    }
    if (_calendar == null ||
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

  /// يحدد الموقع بالجهاز. عند الفشل يبقى الموقع المحفوظ كما هو.
  Future<void> useCurrentLocation() async {
    if (busy || _disposed) return;
    busy = true;
    issue = null;
    locationFailure = null;
    fetchFailed = false;
    _changed();
    try {
      final found = await _device.locate(askPermission: true);
      if (_disposed) return;
      await _apply(
        'gps',
        nearestCity(cities, found.latitude, found.longitude),
        found.latitude,
        found.longitude,
      );
    } on LocationIssue catch (e) {
      locationFailure = e.kind;
      issue = e.message;
      busy = false;
      _changed();
      return;
    } catch (e) {
      debugPrint('Riwaa could not save location: ${e.runtimeType}');
      issue = 'تعذّر حفظ إعدادات الموقع. حاولي مرة أخرى.';
      busy = false;
      _changed();
      return;
    }
    busy = false;
    await refresh();
  }

  Future<void> selectCity(City value) async {
    if (busy || _disposed) return;
    busy = true;
    issue = null;
    locationFailure = null;
    _changed();
    try {
      await _apply('city', value, value.lat, value.lng);
    } catch (e) {
      debugPrint('Riwaa could not save location: ${e.runtimeType}');
    }
    busy = false;
    await refresh();
  }

  Future<void> setMethod(int value) async {
    if (busy || _disposed || value == method) return;
    if (!prayerMethods.containsKey(value)) return;
    busy = true;
    issue = null;
    method = value;
    _changed();
    try {
      await _prefs?.setInt('prayer.method', method);
      await _reload();
    } catch (e) {
      debugPrint('Riwaa could not save method: ${e.runtimeType}');
    }
    busy = false;
    _changed();
    await refresh();
  }

  Future<void> clearLocation() async {
    if (busy || _disposed) return;
    busy = true;
    issue = null;
    locationFailure = null;
    fetchFailed = false;
    source = '';
    city = null;
    _lat = _lng = null;
    _calendar = null;
    _cached = false;
    _label = null;
    _changed();
    try {
      if (enabled) {
        enabled = false;
        await _safeClear();
        await _saveReminders?.call(false);
      }
      for (final key in ['source', 'cityId', 'lat', 'lng', 'cache', 'gps']) {
        await _prefs?.remove('prayer.$key');
      }
    } catch (_) {
      issue = 'تعذّر حفظ إعدادات الموقع. حاولي مرة أخرى.';
    } finally {
      busy = false;
      _changed();
    }
  }

  Future<void> _apply(String from, City? near, double lat, double lng) async {
    final moved =
        from != source ||
        near?.id != city?.id ||
        _lat == null ||
        (lat - _lat!).abs() > 0.02 ||
        (lng - _lng!).abs() > 0.02;
    source = from;
    city = near;
    _lat = lat;
    _lng = lng;
    await _persistPlace();
    if (moved) await _reload();
  }

  Future<void> _persistPlace() async {
    await _prefs?.setString('prayer.source', source);
    await _prefs?.setDouble('prayer.lat', _lat!);
    await _prefs?.setDouble('prayer.lng', _lng!);
    if (city == null) {
      await _prefs?.remove('prayer.cityId');
    } else {
      await _prefs?.setString('prayer.cityId', city!.id);
    }
  }

  /// بعد تغيّر الموقع أو الطريقة: لا يبقى جدول ولا تذكير للإعداد السابق.
  Future<void> _reload() async {
    _calendar = null;
    _cached = false;
    _label = null;
    if (enabled) await _safeClear();
    _readCache();
  }

  Future<void> refresh() async {
    if (busy || !configured || _disposed) return;
    busy = true;
    issue = null;
    locationFailure = null;
    fetchFailed = false;
    _lastAttempt = _clock();
    _changed();
    try {
      if (_lat == null || _lng == null) {
        final found = await _device.locate(askPermission: false);
        _lat = found.latitude;
        _lng = found.longitude;
        city = nearestCity(cities, found.latitude, found.longitude);
        await _persistPlace();
      }
      final place = useGps
          ? PrayerPlace.gps(_lat!, _lng!, name: city?.nameAr)
          : PrayerPlace.city(_lat!, _lng!, name: city?.nameAr);
      final calendar = await _repo.load(place, resolvedMethod, _clock());
      if (_disposed) return;
      _label = place.label;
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
      locationFailure = e.kind;
      issue = e.message;
      _cached = _calendar != null;
    } catch (e) {
      final reason = e is PrayerFetchException ? e.reason : '${e.runtimeType}';
      debugPrint('Riwaa prayer times unavailable: $reason');
      _cached = _calendar != null;
      fetchFailed = true;
      issue = e is FormatException
          ? 'وصل رد غير متوقع من خدمة المواقيت، جرّبي مرة ثانية'
          : networkMessage;
      if (enabled && _calendar == null) {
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
