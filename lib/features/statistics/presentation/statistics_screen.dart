import 'package:flutter/material.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../../khatmah/presentation/khatmah_controller.dart';
import '../data/activity_log.dart';
import '../domain/summary.dart';

const _labels = {
  'surah': 'السور المقروءة',
  'ayah': 'الآيات المقروءة',
  'dhikr': 'الأذكار المكتملة',
  'tasbeeh': 'مرات التسبيح',
};

const _icons = {
  'surah': Icons.menu_book_outlined,
  'ayah': Icons.bookmark_border,
  'dhikr': Icons.auto_awesome_outlined,
  'tasbeeh': Icons.blur_circular,
};

const _weekdays = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, required this.log, this.khatmah});
  final ActivityLog? log;
  final KhatmahController? khatmah;
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late final _stream = widget.log?.watch();
  int _range = 1; // 0 اليوم · 1 الأسبوع · 2 الشهر

  @override
  void initState() {
    super.initState();
    widget.khatmah?.load();
  }

  static const _rangeLabels = ['اليوم', 'الأسبوع', 'الشهر'];
  static const _rangeCaption = ['هذا اليوم', 'هذا الأسبوع', 'هذا الشهر'];

  DateTime _rangeStart(DateTime now) => switch (_range) {
    0 => DateTime(now.year, now.month, now.day),
    1 => weekStart(now),
    _ => DateTime(now.year, now.month),
  };

  Widget _segmented() => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: context.tint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        for (var i = 0; i < _rangeLabels.length; i++)
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _range = i),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  // في الوضع الداكن لا نستخدم الأبيض: نأخذ لون السطح.
                  color: _range == i
                      ? Theme.of(context).colorScheme.surface
                      : Colors.transparent,
                  border: _range == i
                      ? Border.all(color: context.line)
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _rangeLabels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: _range == i ? FontWeight.w700 : FontWeight.w500,
                    color: _range == i ? context.ink : context.muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _statCard(String key, Map<String, int> sum, Map<String, int> period) =>
      Panel(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Muted(
                    '${arabicNumber(period[key] ?? 0)} ${_rangeCaption[_range]}',
                  ),
                ),
                IconChip(_icons[key]!, bronze: key == 'ayah'),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              arabicNumber(sum[key] ?? 0),
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
            ),
            Muted(_labels[key]!),
          ],
        ),
      );

  Widget _chart(List<Entry> log, DateTime now) {
    final days = <DateTime>[
      for (var i = 6; i >= 0; i--)
        DateTime(now.year, now.month, now.day - i),
    ];
    final values = [
      for (final day in days)
        log
            .where((e) => e.day == dayKey(day))
            .fold<int>(0, (sum, e) => sum + e.value),
    ];
    final max = values.fold<int>(0, (m, v) => v > m ? v : m);
    final peak = values.isEmpty ? -1 : values.indexOf(max);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const SectionTitle('النشاط خلال ٧ أيام'),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: RiwaaColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Muted('الأعلى'),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 108,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            height: max == 0
                                ? 6
                                : (14 + (values[i] / max) * 62).toDouble(),
                            decoration: BoxDecoration(
                              color: i == peak
                                  ? RiwaaColors.gold
                                  : context.brand.withValues(alpha: .22),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Muted(
                          _weekdays[(days[i].weekday + 1) % 7],
                          align: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _khatmahPanel(BuildContext context) {
    final controller = widget.khatmah;
    if (controller == null) {
      return const Panel(child: Text('تقدم الختمة: غير متاح في هذه النسخة.'));
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final all = controller.all;
        if (all.isEmpty) {
          return const Panel(
            child: Text('تقدم الختمة: لا توجد ختمة بعد. أنشئيها من الرئيسية.'),
          );
        }
        final khatmah = all.first;
        final ratio = (controller.viewOf(khatmah.id)?.ratio ?? 0.0).clamp(
          0.0,
          1.0,
        );
        return Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'الختمة الحالية',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Muted(
                    '${arabicNumber((ratio * 604).round())} من ٦٠٤ صفحة',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 5,
                  backgroundColor: context.line,
                  color: context.brand,
                ),
              ),
              const SizedBox(height: 6),
              Muted('${khatmah.name} · ${khatmah.status.label}'),
            ],
          ),
        );
      },
    );
  }

  /// أطول سلسلة أيام متتابعة فيها نشاط، تنتهي اليوم أو أمس.
  int _streak(List<Entry> log, DateTime now) {
    final days = {for (final e in log) if (e.value > 0) e.day};
    var count = 0;
    var cursor = DateTime(now.year, now.month, now.day);
    if (!days.contains(dayKey(cursor))) {
      cursor = DateTime(now.year, now.month, now.day - 1);
    }
    while (days.contains(dayKey(cursor))) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Entry>>(
    stream: _stream,
    builder: (context, snapshot) {
      final log = snapshot.data;
      final now = widget.log?.clock() ?? DateTime.now();
      return RiwaaPage(
        title: 'إحصائياتي',
        children: [
          if (widget.log == null || snapshot.hasError)
            const Muted('غير متاح: تعذّر قراءة سجل النشاط.')
          else if (log == null)
            const LinearProgressIndicator()
          else ...[
            _segmented(),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _statCard(
                    'ayah',
                    totals(log, now),
                    totals(log, now, from: _rangeStart(now)),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _statCard(
                    'surah',
                    totals(log, now),
                    totals(log, now, from: _rangeStart(now)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _statCard(
                    'tasbeeh',
                    totals(log, now),
                    totals(log, now, from: _rangeStart(now)),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _statCard(
                    'dhikr',
                    totals(log, now),
                    totals(log, now, from: _rangeStart(now)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            _chart(log, now),
            const SizedBox(height: 9),
            _khatmahPanel(context),
            const SizedBox(height: 9),
            Panel(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${arabicNumber(_streak(log, now))} أيام متتالية من الذكر',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Muted('استمري'),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.local_fire_department_outlined,
                    size: 18,
                    color: RiwaaColors.gold,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Muted(
              'تُحسب من بدء تسجيل النشاط على هذا الجهاز.',
              align: TextAlign.center,
            ),
          ],
        ],
      );
    },
  );
}
