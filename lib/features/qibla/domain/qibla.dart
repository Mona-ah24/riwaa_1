import 'dart:math' as math;

double normalize(double d) => (d % 360 + 360) % 360;

/// الاتجاه الابتدائي على الدائرة الكبرى نحو الكعبة، من الشمال الحقيقي.
double qiblaBearing(double lat, double lon) {
  const rad = math.pi / 180;
  final a = lat * rad, b = 21.4225 * rad, d = (39.8262 - lon) * rad;
  return normalize(
    math.atan2(
          math.sin(d) * math.cos(b),
          math.cos(a) * math.sin(b) - math.sin(a) * math.cos(b) * math.cos(d),
        ) /
        rad,
  );
}

/// الانحراف موجب نحو الشرق.
double trueHeading(double magnetic, double declination) =>
    normalize(magnetic + declination);

/// يقيس ارتجاف القراءة لا دوران الجهاز المنتظم. null قبل اكتمال العينات.
bool? isStable(List<double> h) {
  if (h.length < 10) return null;
  double diff(double a, double b) => (b - a + 540) % 360 - 180;
  var sum = 0.0;
  for (var i = 2; i < h.length; i++) {
    sum += diff(diff(h[i - 2], h[i - 1]), diff(h[i - 1], h[i])).abs();
  }
  return sum / (h.length - 2) < 4;
}

String directionName(double d) => const [
  'شمال', 'شمال شرقي', 'شرق', 'جنوب شرقي',
  'جنوب', 'جنوب غربي', 'غرب', 'شمال غربي',
][((normalize(d) + 22.5) ~/ 45) % 8];
