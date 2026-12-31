import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/hijri_date.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/prayer_times_repository.dart';

import 'prayer_controller.dart';

const _icons = {
  Prayer.fajr: Icons.wb_twilight,
  Prayer.dhuhr: Icons.light_mode_outlined,
  Prayer.asr: Icons.light_mode_outlined,
  Prayer.maghrib: Icons.wb_twilight,
  Prayer.isha: Icons.dark_mode_outlined,
};

String _two(int value) =>
    '${value < 10 ? arabicNumber(0) : ''}${arabicNumber(value)}';

/// يحوّل «16:35» إلى «٤:٣٥ م».
String formatTime12(String clock) {
  final parts = clock.split(':');
  final hour = int.parse(parts[0]);
  final shown = hour % 12 == 0 ? 12 : hour % 12;
  return '${arabicNumber(shown)}:${_two(int.parse(parts[1]))} '
      '${hour < 12 ? 'ص' : 'م'}';
}

/// ساعات:دقائق:ثوانٍ، بتقريب جزء الثانية للأعلى.
String formatCountdown(Duration left) {
  final total = left.isNegative
      ? 0
      : (left.inMicroseconds / Duration.microsecondsPerSecond).ceil();
  return '${_two(total ~/ 3600)}:${_two(total ~/ 60 % 60)}:${_two(total % 60)}';
}

/// «2026-12-29» بأرقام عربية، مع «/» حتى لا ينعكس ترتيبه في النص العربي.
String _arabicDate(String date) =>
    date.split('-').map((part) {
      final value = int.tryParse(part);
      return value == null ? part : arabicNumber(value);
    }).join('/');

String _stamp(DateTime d) =>
    '${arabicNumber(d.day)}/${arabicNumber(d.month)}/${arabicNumber(d.year)}، '
    '${formatTime12('${d.hour}:${d.minute}')}';

class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({
    super.key,
    required this.snapshot,
    required this.controller,
    this.onTap,
  });
  final PrayerSnapshot? snapshot;
  final PrayerController controller;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final next = snapshot?.nextPrayer;
    return Panel(
      color: RiwaaColors.green,
      border: RiwaaColors.green,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: CustomPaint(
        painter: const GeometricLines(Color(0x66859B82)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Muted('الصلاة القادمة', color: Color(0xFFDDE8E1)),
                    Text(
                      prayerLabels[next] ?? 'المواقيت غير متوفرة',
                      style: const TextStyle(
                        color: RiwaaColors.paper,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Muted(
                      snapshot == null
                          ? 'اضبطي الموقع لحساب المواقيت'
                          : '${snapshot!.location}${snapshot!.cached ? ' · محفوظة' : ''}',
                      color: const Color(0xFFDDE8E1),
                    ),
                    if (snapshot?.nextPrayer != null)
                      _Countdown(
                        controller: controller,
                        snapshot: snapshot!,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    snapshot?.nextTime == null
                        ? '–'
                        : formatTime12(snapshot!.nextTime!),
                    style: const TextStyle(
                      color: Color(0xFFF1D7AD),
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// يتحدث وحده كل ثانية، ويتوقف مؤقّته حين تُخفى الشاشة أو تُغلق.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.controller, required this.snapshot});
  final PrayerController controller;
  final PrayerSnapshot snapshot;
  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TickerMode.valuesOf(context).enabled) {
      _timer ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _tick() {
    final current = widget.controller.snapshot;
    if (current?.nextPrayer != widget.snapshot.nextPrayer ||
        current?.gregorianDate != widget.snapshot.gregorianDate) {
      widget.controller.refreshDisplay();
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.controller.timeLeft;
    if (left == null) return const SizedBox.shrink();
    return Muted(
      'متبقي ${formatCountdown(left)}${widget.snapshot.isTomorrow ? ' · غدًا' : ''}',
      color: const Color(0xFFDDE8E1),
    );
  }
}

class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key, required this.controller});
  final PrayerController controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final data = controller.snapshot;
      final today = DateTime.now();
      final dateLine = data == null
          ? hijriLabel(today)
          : '${_arabicDate(data.hijriDate)} · ${_arabicDate(data.gregorianDate)}';
      return RiwaaPage(
        title: 'مواقيت الصلاة',
        caption: dateLine,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: controller.busy ? null : () => context.push('/settings'),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: context.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 15),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          data?.location ?? 'لم يُحدّد الموقع',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      const Icon(Icons.expand_more, size: 16),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.busy
                    ? null
                    : () => context.push('/settings'),
                child: const Text('تغيير الموقع'),
              ),
              if (data != null && data.cached)
                const Muted('مواقيت محفوظة'),
            ],
          ),
          const SizedBox(height: 4),
          RowPanel(
            icon: Icons.explore_outlined,
            title: 'اتجاه القبلة',
            onTap: () => context.push('/qibla'),
          ),
          if (controller.busy)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(),
            ),
          if (controller.issue != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Muted(controller.issue!),
            ),
          if (data != null && data.cached && controller.lastUpdated != null)
            Muted('آخر تحديث: ${_stamp(controller.lastUpdated!.toLocal())}'),
          if (controller.configured)
            TextButton.icon(
              onPressed: controller.busy
                  ? null
                  : controller.refresh,
              icon: const Icon(Icons.refresh),
              label: Text(
                controller.fetchFailed ? 'إعادة المحاولة' : 'تحديث المواقيت',
              ),
            ),
          const SizedBox(height: 8),
          NextPrayerCard(snapshot: data, controller: controller),
          if (data != null) ...[
            const SizedBox(height: 9),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Builder(
                builder: (context) {
                  int? minutesOf(String? raw) {
                    if (raw == null) return null;
                    final parts = raw.split(':');
                    if (parts.length < 2) return null;
                    final hour = int.tryParse(parts[0]);
                    final minute = int.tryParse(parts[1]);
                    if (hour == null || minute == null) return null;
                    return hour * 60 + minute;
                  }

                  String fmt(int total) {
                    final m = total % 1440;
                    final hour = m ~/ 60;
                    final minute = m % 60;
                    final period = hour < 12 ? 'ص' : 'م';
                    final h12 = hour % 12 == 0 ? 12 : hour % 12;
                    return '${arabicNumber(h12)}:'
                        '${minute.toString().padLeft(2, '0')} $period';
                  }

                  final maghrib = minutesOf(data.times[Prayer.maghrib]);
                  var fajr = minutesOf(data.times[Prayer.fajr]);
                  if (maghrib != null && fajr != null && fajr <= maghrib) {
                    fajr += 1440;
                  }
                  final span = (maghrib != null && fajr != null)
                      ? fajr - maghrib
                      : null;
                  Widget cell(String label, String? value) => Expanded(
                    child: Column(
                      children: [
                        Muted(label, align: TextAlign.center),
                        Text(
                          value ?? '–',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                  return Row(
                    children: [
                      cell(
                        'منتصف الليل',
                        span == null ? null : fmt(maghrib! + span ~/ 2),
                      ),
                      Container(width: 1, height: 26, color: context.line),
                      cell(
                        'الثلث الأخير',
                        span == null ? null : fmt(maghrib! + span * 2 ~/ 3),
                      ),
                      Container(width: 1, height: 26, color: context.line),
                      cell('الشروق', data.sunrise == null
                          ? null
                          : formatTime12(data.sunrise!)),
                    ],
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Panel(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  onTap: () => context.push('/settings'),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 17,
                        color: RiwaaColors.gold,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'تنبيه الأذان',
                          style: TextStyle(fontSize: 12.5),
                        ),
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
                    vertical: 8,
                  ),
                  onTap: () => context.push('/adhkar'),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_outlined,
                        size: 17,
                        color: RiwaaColors.gold,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'أذكار بعد الصلاة',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SectionTitle('مواقيت اليوم'),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < Prayer.values.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: context.line),
                  Container(
                    color:
                        Prayer.values[i] == data?.nextPrayer &&
                            data?.isTomorrow == false
                        ? context.tint
                        : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Prayer.values[i] == data?.nextPrayer &&
                                  data?.isTomorrow == false
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_none,
                          size: 17,
                          color:
                              Prayer.values[i] == data?.nextPrayer &&
                                  data?.isTomorrow == false
                              ? RiwaaColors.gold
                              : context.muted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          data == null
                              ? '–'
                              : formatTime12(data.times[Prayer.values[i]]!),
                          style: TextStyle(
                            color: Prayer.values[i] == data?.nextPrayer &&
                                    data?.isTomorrow == false
                                ? context.ink
                                : context.muted,
                          ),
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              prayerLabels[Prayer.values[i]]!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (Prayer.values[i] == data?.nextPrayer &&
                                data?.isTomorrow == false)
                              const Muted('القادمة', color: RiwaaColors.gold),
                          ],
                        ),
                        const SizedBox(width: 8),
                        IconChip(_icons[Prayer.values[i]]!),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            child: Row(
              children: [
                const Icon(Icons.wb_twilight, size: 18),
                const SizedBox(width: 8),
                const Expanded(child: Muted('الشروق')),
                Muted(
                  data?.sunrise == null ? '–' : formatTime12(data!.sunrise!),
                ),
              ],
            ),
          ),
          if (data != null)
            Muted(
              'المصدر: AlAdhan · ${data.method}. قارني المواقيت بجدول مسجدك المحلي.',
              align: TextAlign.center,
            )
          else
            const Muted(
              'لا تُعرض أوقات تقديرية أو تجريبية.',
              align: TextAlign.center,
            ),
        ],
      );
    },
  );
}
