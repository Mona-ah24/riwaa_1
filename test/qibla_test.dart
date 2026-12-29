import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/qibla/domain/qibla.dart';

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
}
