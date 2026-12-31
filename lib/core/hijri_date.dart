import 'package:hijri/hijri_calendar.dart';

import 'widgets/riwaa_widgets.dart';

/// أسماء الأشهر الهجرية بالترتيب.
const hijriMonths = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

const hijriWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// «٢٠ رجب ١٤٤٨هـ» — تحويل محلي بلا إنترنت (تقويم أم القرى).
String hijriLabel(DateTime date) {
  final hijri = HijriCalendar.fromDate(date);
  final month = (hijri.hMonth >= 1 && hijri.hMonth <= 12)
      ? hijriMonths[hijri.hMonth - 1]
      : '';
  return '${arabicNumber(hijri.hDay)} $month ${arabicNumber(hijri.hYear)}هـ';
}

/// «الثلاثاء ٢٠ رجب ١٤٤٨هـ»
String hijriWithWeekday(DateTime date) =>
    '${hijriWeekdays[date.weekday - 1]} ${hijriLabel(date)}';
