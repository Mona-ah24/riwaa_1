import 'dart:math' as math;

class City {
  const City({
    required this.id,
    required this.nameAr,
    required this.countryAr,
    required this.countryCode,
    required this.lat,
    required this.lng,
  });
  final String id, nameAr, countryAr, countryCode;
  final double lat, lng;
  String get label => '$nameAr، $countryAr';

  factory City.fromJson(Map<String, dynamic> x) => City(
    id: x['id'] as String,
    nameAr: x['nameAr'] as String,
    countryAr: x['countryAr'] as String,
    countryCode: x['countryCode'] as String,
    lat: (x['lat'] as num).toDouble(),
    lng: (x['lng'] as num).toDouble(),
  );
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  double rad(double degrees) => degrees * math.pi / 180;
  final a =
      math.pow(math.sin(rad(lat2 - lat1) / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
  return 2 * 6371 * math.asin(math.min(1, math.sqrt(a)));
}

/// أقرب مدينة، أو null إن كانت كل المدن أبعد من [maxKm] حتى لا يُسمّى
/// الموقع باسم مدينة بعيدة عنه.
City? nearestCity(
  List<City> cities,
  double lat,
  double lng, {
  double maxKm = 150,
}) {
  City? best;
  var distance = maxKm;
  for (final city in cities) {
    final km = haversineKm(lat, lng, city.lat, city.lng);
    if (km <= distance) {
      best = city;
      distance = km;
    }
  }
  return best;
}
