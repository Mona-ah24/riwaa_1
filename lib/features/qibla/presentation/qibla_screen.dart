import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geomag/geomag.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../../prayer_times/domain/city.dart';
import '../../prayer_times/domain/prayer_times_repository.dart';
import '../../prayer_times/presentation/location_form.dart';
import '../domain/qibla.dart';

enum QiblaAlignment { weak, off, aligned }

class QiblaController extends ChangeNotifier {
  QiblaController(this._device, this._prefs, this.cities) {
    final lat = _prefs?.getDouble('qibla.lat');
    final lon = _prefs?.getDouble('qibla.lon');
    if (lat != null && lon != null) {
      _apply(_prefs?.getString('qibla.name') ?? 'آخر موقع', lat, lon);
      status = 'آخر موقع محفوظ';
    }
  }
  final DevicePrayerLocation _device;
  final SharedPreferences? _prefs;
  final List<City> cities;
  final _samples = <double>[];
  StreamSubscription<CompassEvent>? _sub;
  Timer? _wait;
  String? name, status, issue;
  double? bearing, accuracy, distanceKm;

  /// قراءة البوصلة والاستقامة منفصلتان كي لا تُبنى الشاشة مع كل قراءة.
  final heading = ValueNotifier<double?>(null);
  final alignment = ValueNotifier(QiblaAlignment.off);
  final _sinceBuzz = Stopwatch();
  double declination = 0;
  bool? stable;
  bool noSensor = false, busy = false, _disposed = false;

  void _apply(String label, double lat, double lon) {
    name = label;
    bearing = qiblaBearing(lat, lon);
    distanceKm = kaabaDistanceKm(lat, lon);
    declination = GeoMag().calculate(lat, lon, 0, DateTime.now()).dec;
  }

  Future<void> setPlace(String label, double lat, double lon) async {
    _apply(label, lat, lon);
    status = 'محدد';
    issue = null;
    _align();
    notifyListeners();
    await _prefs?.setString('qibla.name', label);
    await _prefs?.setDouble('qibla.lat', lat);
    await _prefs?.setDouble('qibla.lon', lon);
  }

  Future<void> locate() async {
    if (busy) return;
    busy = true;
    issue = null;
    notifyListeners();
    try {
      final p = await _device.locate(askPermission: true);
      if (_disposed) return;
      final near = nearestCity(cities, p.latitude, p.longitude);
      await setPlace(
        near == null ? 'موقع الجهاز' : 'موقع الجهاز (${near.nameAr})',
        p.latitude,
        p.longitude,
      );
    } on LocationIssue catch (e) {
      issue = e.message;
    }
    if (_disposed) return;
    busy = false;
    notifyListeners();
  }

  void listen() {
    if (_sub != null) return;
    recheck();
    _wait = Timer(const Duration(seconds: 3), _fail);
    final events = FlutterCompass.events;
    if (events == null) return _fail();
    _sub = events.listen((e) {
      final h = e.heading;
      if (h != null) addReading(h, e.accuracy);
    }, onError: (_) => _fail());
  }

  /// ‏-1 دقة غير موثوقة، و45 دقة منخفضة.
  bool get _weakSensor =>
      accuracy != null && (accuracy! < 0 || accuracy! >= 45);

  @visibleForTesting
  void addReading(double h, double? newAccuracy) {
    _wait?.cancel();
    final before = (heading.value == null, noSensor, stable, accuracy);
    noSensor = false;
    accuracy = newAccuracy;
    _samples.add(h);
    if (_samples.length > 10) _samples.removeAt(0);
    stable = _weakSensor ? false : isStable(_samples);
    heading.value = h;
    _align();
    if (before != (false, noSensor, stable, accuracy)) notifyListeners();
  }

  void _align() {
    final h = heading.value, b = bearing;
    final next = stable == false
        ? QiblaAlignment.weak
        : stable == true &&
              h != null &&
              b != null &&
              isFacingQibla(trueHeading(h, declination), b)
        ? QiblaAlignment.aligned
        : QiblaAlignment.off;
    if (next == alignment.value) return;
    alignment.value = next;
    // مهلة تمنع تكرار الاهتزاز عند تذبذب القراءة على حد الهامش.
    if (next == QiblaAlignment.aligned &&
        (!_sinceBuzz.isRunning || _sinceBuzz.elapsedMilliseconds > 2000)) {
      _sinceBuzz
        ..reset()
        ..start();
      HapticFeedback.lightImpact();
    }
  }

  void _fail() {
    noSensor = true;
    notifyListeners();
  }

  void recheck() {
    _samples.clear();
    stable = null;
    _align();
    notifyListeners();
  }

  void stop() {
    _wait?.cancel();
    _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    heading.dispose();
    alignment.dispose();
    super.dispose();
  }
}

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({
    super.key,
    required this.device,
    required this.cities,
    this.preferences,
  });
  final List<City> cities;
  final DevicePrayerLocation device;
  final SharedPreferences? preferences;
  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> with WidgetsBindingObserver {
  late final c = QiblaController(
    widget.device,
    widget.preferences,
    widget.cities,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c.listen();
    // لا نستبدل مدينة محفوظة اختارتها المستخدمة.
    if (c.bearing == null) c.locate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      state == AppLifecycleState.resumed ? c.listen() : c.stop();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    c.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final city = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CityPicker(
        cities: c.cities,
        selected: c.cities.where((x) => x.label == c.name).firstOrNull,
      ),
    );
    if (city != null && mounted) {
      await c.setPlace(city.label, city.lat, city.lng);
    }
  }

  void _calibrate() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('معايرة البوصلة'),
      content: const Text(
        'حرّكي الهاتف على شكل الرقم ٨ بعيدًا عن المعادن والمغناطيس. معايرة المستشعر نفسه تتم من النظام، وهنا نعيد فحص استقرار القراءة.',
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            c.recheck();
          },
          child: const Text('أعيدي الفحص'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final bearing = c.bearing, distance = c.distanceKm;
      final quality = switch (c.stable) {
        null => 'جارٍ فحص القراءة…',
        false => 'قراءة غير مستقرة',
        true when c.accuracy != null && c.accuracy! > 0 && c.accuracy! <= 15 =>
          'دقة عالية',
        true => 'قراءة مستقرة',
      };
      return RiwaaPage(
        title: 'اتجاه القبلة',
        caption: 'أبعِدي الجوال عن المعادن، وحرّكيه ببطء حتى يستقر المؤشر',
        children: [
          Panel(
            child: Column(
              children: [
                Text(c.name ?? 'لم يُحدّد الموقع'),
                Muted(c.busy ? 'جارٍ تحديد الموقع…' : c.status ?? 'غير محدد'),
                FilledButton(
                  onPressed: c.busy ? null : c.locate,
                  child: const Text('تحديث الموقع'),
                ),
                TextButton(
                  onPressed: c.busy ? null : _pick,
                  child: const Text('اختيار من القائمة'),
                ),
              ],
            ),
          ),
          if (c.issue != null) ...[
            Muted(c.issue!),
            Wrap(
              spacing: 8,
              children: [
                const TextButton(
                  onPressed: Geolocator.openAppSettings,
                  child: Text('إعدادات التطبيق'),
                ),
                const TextButton(
                  onPressed: Geolocator.openLocationSettings,
                  child: Text('إعدادات الموقع'),
                ),
              ],
            ),
          ],
          if (bearing != null && distance != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Panel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${arabicNumber(bearing.round() % 360)}°',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Muted(
                          'من الشمال',
                          align: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Panel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${arabicNumber(distance.round())} كم',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Muted(
                          'إلى الكعبة',
                          align: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Muted(
              '${directionName(bearing)} · ${c.name ?? 'موقعك الحالي'}',
              align: TextAlign.center,
            ),
          ],
          if (c.noSensor)
            const Muted('البوصلة غير متاحة على هذا الجهاز.')
          else if (bearing != null && c.heading.value != null) ...[
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: c.alignment,
              builder: (context, state, _) => _AlignmentBar(state),
            ),
            const Icon(Icons.arrow_drop_down, size: 32),
            Center(
              child: RepaintBoundary(
                child: ValueListenableBuilder(
                  valueListenable: c.heading,
                  // القرص يُرسم مرة، ويتغير دورانه فقط.
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: const Size.square(260),
                      painter: _Dial(
                        bearing,
                        Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  builder: (context, heading, dial) => Transform.rotate(
                    angle:
                        -trueHeading(heading ?? 0, c.declination) *
                        math.pi /
                        180,
                    child: dial,
                  ),
                ),
              ),
            ),
            Muted(quality, align: TextAlign.center),
            OutlinedButton(
              onPressed: _calibrate,
              child: const Text('معايرة البوصلة'),
            ),
          ],
          if (bearing != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RiwaaColors.gold.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 17,
                    color: RiwaaColors.gold,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Muted(
                      'إذا تحرّك المؤشر كثيرًا، أبعِدي الجوال عن المعادن '
                      'وأعيدي المعايرة بتحريكه على شكل ٨.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Muted(
              'الاتجاه محسوب من موقعك الحالي، ويعمل دون إنترنت.',
              align: TextAlign.center,
            ),
          ],
        ],
      );
    },
  );
}

class _AlignmentBar extends StatelessWidget {
  const _AlignmentBar(this.state);
  final QiblaAlignment state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final aligned = state == QiblaAlignment.aligned;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: aligned ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          switch (state) {
            QiblaAlignment.aligned => 'أنت الآن باتجاه القبلة الصحيحة ✓',
            QiblaAlignment.off => 'وجّه جهازك نحو علامة الكعبة',
            QiblaAlignment.weak => 'حرّك جهازك على شكل ٨ للمعايرة',
          },
          textAlign: TextAlign.center,
          style: TextStyle(
            color: aligned ? colors.onPrimary : colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _Dial extends CustomPainter {
  const _Dial(this.bearing, this.color);
  final double bearing;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final line = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.translate(r, r);
    canvas.drawCircle(Offset.zero, r - 2, line);
    for (final (i, letter) in const ['ش', 'ق', 'ج', 'غ'].indexed) {
      final text = TextPainter(
        text: TextSpan(
          text: letter,
          style: TextStyle(color: color, fontSize: 20),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      canvas.save();
      canvas.rotate(i * math.pi / 2);
      text.paint(canvas, Offset(-text.width / 2, -r + 10));
      canvas.restore();
    }
    canvas.rotate(bearing * math.pi / 180);
    canvas.drawLine(Offset.zero, Offset(0, -r + 62), line);
    final kaaba = Rect.fromLTWH(-13, -r + 38, 26, 26);
    canvas.drawRect(kaaba, Paint()..color = Colors.black);
    canvas.drawRect(kaaba, line);
    canvas.drawRect(
      Rect.fromLTWH(-13, -r + 44, 26, 4),
      Paint()..color = Colors.amber,
    );
  }

  @override
  bool shouldRepaint(_Dial old) =>
      old.bearing != bearing || old.color != color;
}
