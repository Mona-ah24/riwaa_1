import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/prayer_times_repository.dart';

class GeolocatorPrayerLocation implements DevicePrayerLocation {
  const GeolocatorPrayerLocation();

  @override
  Future<PrayerPlace> locate({required bool askPermission}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationIssue(
          'خدمة الموقع متوقفة. فعّليها أو اختاري المدينة يدويًا.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (askPermission &&
          (permission == LocationPermission.denied ||
              permission == LocationPermission.unableToDetermine)) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationIssue(
          'إذن الموقع مرفوض. فعّليه من إعدادات الجهاز أو استخدمي المدينة.',
        );
      }
      if (permission == LocationPermission.denied ||
          (permission == LocationPermission.unableToDetermine &&
              (!kIsWeb || !askPermission))) {
        throw const LocationIssue(
          'لم يُمنح إذن الموقع. استخدمي المدينة أو امنحي الإذن عند الطلب.',
        );
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 14),
        ),
      );
      if (!pos.latitude.isFinite || !pos.longitude.isFinite) {
        throw const LocationIssue('تعذّر تحديد الموقع. اختاري المدينة يدويًا.');
      }
      return PrayerPlace.gps(pos.latitude, pos.longitude);
    } on LocationIssue {
      rethrow;
    } catch (_) {
      throw const LocationIssue(
        'تعذّر الحصول على موقع الجهاز. تأكدي من إذن الموقع أو اختاري المدينة يدويًا.',
      );
    }
  }
}
