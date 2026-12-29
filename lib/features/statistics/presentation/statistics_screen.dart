import 'package:flutter/material.dart';

import '../../../core/widgets/riwaa_widgets.dart';
import '../data/activity_log.dart';
import '../domain/summary.dart';

const _labels = {
  'surah': 'السور المقروءة',
  'ayah': 'الآيات المقروءة',
  'dhikr': 'الأذكار المكتملة',
  'tasbeeh': 'مرات التسبيح',
};

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, required this.log});
  final ActivityLog? log;
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late final _stream = widget.log?.watch();

  Widget _card(String title, Map<String, int> sum) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final x in _labels.entries)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(x.value), Text(arabicNumber(sum[x.key]!))],
            ),
        ],
      ),
    ),
  );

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
            _card('الإجمالي', totals(log, now)),
            _card(
              'اليوم',
              totals(log, now, from: DateTime(now.year, now.month, now.day)),
            ),
            _card('هذا الأسبوع', totals(log, now, from: weekStart(now))),
            _card(
              'هذا الشهر',
              totals(log, now, from: DateTime(now.year, now.month)),
            ),
            const Muted('تُحسب من بدء تسجيل الإحصائيات على هذا الجهاز.'),
          ],
          const SizedBox(height: 9),
          const Panel(
            child: Text('تقدم الختمة: غير متاح بعد (وحدة الختمات غير موجودة).'),
          ),
        ],
      );
    },
  );
}
