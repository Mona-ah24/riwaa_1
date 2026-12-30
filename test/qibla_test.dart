import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/prayer_times/data/geolocator_prayer_location.dart';
import 'package:riwaa_app/features/qibla/domain/qibla.dart';
import 'package:riwaa_app/features/qibla/presentation/qibla_screen.dart';

void main() {
  test('زوايا القبلة لمدن معروفة', () {
    for (final (lat, lon, expected) in const [
      (21.4858, 39.1925, 96.0),
      (24.7136, 46.6753, 243.8),
      (30.0444, 31.2357, 136.1),
      (-6.2088, 106.8456, 295.2),
      (15.9430, 48.7873, 304.2),
      (51.5074, -0.1278, 119.0),
    ]) {
      expect(qiblaBearing(lat, lon), closeTo(expected, 0.5));
    }
  });

  test('تصحيح الانحراف يلتف حول ٣٦٠', () {
    expect(trueHeading(358, 5), 3);
    expect(trueHeading(2, -5), 357);
  });

  test('الدوران المنتظم مستقر، والارتجاف ليس مستقرًا', () {
    expect(isStable([for (var i = 0; i < 10; i++) (350.0 + i * 3) % 360]), isTrue);
    expect(isStable([for (var i = 0; i < 10; i++) i.isEven ? 10 : 30]), isFalse);
    expect(isStable([1, 2]), isNull);
  });

  test('هامش الاستقامة ±٣ درجات ويلتف حول الشمال', () {
    expect(isFacingQibla(359, 2), isTrue);
    expect(isFacingQibla(2, 359), isTrue);
    expect(isFacingQibla(100, 103), isTrue);
    expect(isFacingQibla(100, 103.5), isFalse);
  });

  test('المسافة إلى الكعبة', () {
    expect(kaabaDistanceKm(kaabaLat, kaabaLon), closeTo(0, 0.01));
    expect(kaabaDistanceKm(24.7136, 46.6753), closeTo(790.3, 5));
  });

  test('اهتزاز واحد عند الاستقامة، ولا استقامة مع دقة ضعيفة', () async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    var buzz = 0;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') buzz++;
        return null;
      },
    );
    final c = QiblaController(const GeolocatorPrayerLocation(), null, const []);
    addTearDown(c.dispose);
    await c.setPlace('الرياض', 24.7136, 46.6753);
    final heading = normalize(c.bearing! - c.declination);
    for (var i = 0; i < 12; i++) {
      c.addReading(heading, 15);
    }
    await Future<void>.delayed(Duration.zero);
    expect(c.alignment.value, QiblaAlignment.aligned);
    expect(buzz, 1);
    c.addReading(heading, 45);
    expect(c.alignment.value, QiblaAlignment.weak);
  });
}
