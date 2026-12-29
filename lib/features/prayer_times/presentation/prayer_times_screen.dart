import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/riwaa_theme.dart';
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
      return RiwaaPage(
        title: 'مواقيت الصلاة',
        children: [
          RowPanel(
            icon: Icons.location_on_outlined,
            title: data?.location ?? 'لم يُحدّد الموقع',
            subtitle: data == null
                ? 'اضبطي الموقع من الإعدادات'
                : '${data.zone}${data.cached ? ' · مواقيت محفوظة' : ''}',
            trailing: FilledButton(
              onPressed: controller.busy
                  ? null
                  : () => context.push('/settings'),
              child: const Text('تغيير الموقع', textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(height: 8),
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
          Panel(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Muted('التاريخ الهجري'),
                      Text(
                        data == null ? '–' : _arabicDate(data.hijriDate),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      const Muted('التاريخ الميلادي'),
                      Text(
                        data == null ? '–' : _arabicDate(data.gregorianDate),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          NextPrayerCard(snapshot: data, controller: controller),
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
                        IconChip(_icons[Prayer.values[i]]!),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            prayerLabels[Prayer.values[i]]!,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (Prayer.values[i] == data?.nextPrayer &&
                            data?.isTomorrow == false)
                          const Padding(
                            padding: EdgeInsetsDirectional.only(end: 9),
                            child: Muted('القادمة'),
                          ),
                        Text(
                          data == null
                              ? '–'
                              : formatTime12(data.times[Prayer.values[i]]!),
                        ),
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
