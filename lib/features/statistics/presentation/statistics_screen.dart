import 'package:flutter/material.dart';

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

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, required this.log, this.khatmah});
  final ActivityLog? log;
  final KhatmahController? khatmah;
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late final _stream = widget.log?.watch();

  @override
  void initState() {
    super.initState();
    widget.khatmah?.load();
  }

  /// تقدم الختمات الحقيقي بدل النص القديم «غير متاح».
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
        return Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تقدم الختمة',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final khatmah in all)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          khatmah.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${arabicNumber(((controller.viewOf(khatmah.id)?.ratio ?? 0) * 100).round())}٪ · ${khatmah.status.label}',
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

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
          _khatmahPanel(context),
        ],
      );
    },
  );
}
