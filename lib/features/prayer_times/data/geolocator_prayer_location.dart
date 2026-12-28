import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/prayer_times_repository.dart';

class GeolocatorPrayerLocation implements DevicePrayerLocation {
  const GeolocatorPrayerLocation();

  Never _fail(LocationFailure kind, String reason) {
    debugPrint('Riwaa location failed: $reason');
    throw LocationIssue(kind);
  }

  @override
  Future<PrayerPlace> locate({required bool askPermission}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _fail(LocationFailure.serviceOff, 'location service is off');
      }
      var permission = await Geolocator.checkPermission();
      if (askPermission &&
          (permission == LocationPermission.denied ||
              permission == LocationPermission.unableToDetermine)) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          (permission == LocationPermission.unableToDetermine &&
              (!kIsWeb || !askPermission))) {
        _fail(LocationFailure.denied, 'permission ${permission.name}');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 14),
        ),
      );
      if (!pos.latitude.isFinite || !pos.longitude.isFinite) {
        _fail(LocationFailure.noFix, 'invalid coordinates');
      }
      return PrayerPlace.gps(pos.latitude, pos.longitude);
    } on LocationIssue {
      rethrow;
    } catch (e) {
      // النوع فقط: يميّز المهلة ونقص تعريف الصلاحية في AndroidManifest.
      _fail(LocationFailure.noFix, 'no coordinates (${e.runtimeType})');
    }
  }
}
