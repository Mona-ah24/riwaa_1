import 'package:flutter/material.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/khatmah.dart';
import '../domain/khatmah_plan.dart';
import 'khatmah_controller.dart';

String percentLabel(double ratio) =>
    '${arabicNumber((ratio * 100).round())}٪';

String dayLabel(DateTime date) =>
    '${arabicNumber(date.day)}/${arabicNumber(date.month)}/${arabicNumber(date.year)}';

String timeLabel(int minute) {
  final hour = minute ~/ 60;
  final suffix = hour < 12 ? 'ص' : 'م';
  final display = hour % 12 == 0 ? 12 : hour % 12;
  return '${arabicNumber(display)}:${arabicNumber(minute % 60).padLeft(2, '٠')} $suffix';
}

class KhatmahListScreen extends StatefulWidget {
  const KhatmahListScreen({
    super.key,
    required this.controller,
    this.onOpenReader,
    this.onCreate,
    this.onOpenDetail,
  });

  final KhatmahController controller;
  final void Function(int surah, int ayah)? onOpenReader;
  final VoidCallback? onCreate;
  final void Function(int khatmahId)? onOpenDetail;

  @override
  State<KhatmahListScreen> createState() => _KhatmahListScreenState();
}

class _KhatmahListScreenState extends State<KhatmahListScreen> {
  bool editing = false;

  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ختمتي')),
    body: ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final all = widget.controller.all;
        if (all.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(17),
            child: EmptyPanel(
              icon: Icons.auto_stories_outlined,
              title: 'لا توجد ختمة بعد',
              detail: 'أنشئي ختمة قراءة أو استماع، وحددي مدة إن أردت.',
              // زر الإنشاء في الأعلى.
              key: const ValueKey('khatmah-empty'),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 16),
          children: [
            Row(
              children: [
                Flexible(
                  child: OutlinedButton.icon(
                    onPressed: widget.onCreate,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('ختمة جديدة'),
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: () => setState(() => editing = !editing),
                  child: Text(editing ? 'تم' : 'تعديل'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final khatmah in all)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _KhatmahCard(
                  controller: widget.controller,
                  khatmah: khatmah,
                  editing: editing,
                  onOpen: () => widget.onOpenDetail?.call(khatmah.id),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _KhatmahCard extends StatelessWidget {
  const _KhatmahCard({
    required this.controller,
    required this.khatmah,
    required this.editing,
    required this.onOpen,
  });

  final KhatmahController controller;
  final Khatmah khatmah;
  final bool editing;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final view = controller.viewOf(khatmah.id);
    if (view == null) return const SizedBox.shrink();
    final status = khatmah.status;
    return Panel(
      onTap: editing ? null : onOpen,
      border: status == KhatmahStatus.completed ? RiwaaColors.gold : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  khatmah.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: status == KhatmahStatus.completed
                      ? RiwaaColors.gold.withValues(alpha: .2)
                      : context.tint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: status == KhatmahStatus.completed
                        ? RiwaaColors.gold
                        : context.brand,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Muted(
            '${khatmah.type.label} · البداية ${dayLabel(khatmah.createdAt)}'
            '${khatmah.days == null ? ' · بلا مدة' : ' · ${arabicNumber(khatmah.days!)} يومًا'}',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                percentLabel(view.ratio),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: view.ratio,
                    minHeight: 6,
                    backgroundColor: context.line,
                    color: RiwaaColors.gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Muted(
            status == KhatmahStatus.completed
                ? 'اكتملت ${dayLabel(khatmah.completedAt ?? khatmah.createdAt)}'
                : 'المتبقي ${arabicNumber(view.remaining)} آية'
                      '${view.today == null ? '' : ' · ورد اليوم ${arabicNumber(view.today!.length)} آية'}',
          ),
          if (editing)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () async {
                      final name = await promptName(context, khatmah.name);
                      if (name != null) await controller.rename(khatmah.id, name);
                    },
                    child: const Text('تعديل الاسم'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final ok = await confirm(
                        context,
                        'حذف «${khatmah.name}» وتقدمها وجدولها؟',
                        'حذف',
                      );
                      if (ok) await controller.delete(khatmah.id);
                    },
                    child: const Text('حذف'),
                  ),
                  const Spacer(),
                  if (status != KhatmahStatus.completed)
                    TextButton(
                      onPressed: () => status == KhatmahStatus.paused
                          ? controller.resume(khatmah.id)
                          : controller.pause(khatmah.id),
                      child: Text(
                        status == KhatmahStatus.paused ? 'استئناف' : 'إيقاف مؤقت',
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

Future<String?> promptName(BuildContext context, String initial) async {
  final controller = TextEditingController(text: initial);
  final value = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('اسم الختمة'),
      content: TextField(controller: controller, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
  controller.dispose();
  return value;
}

Future<bool> confirm(BuildContext context, String message, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class KhatmahSetupScreen extends StatefulWidget {
  const KhatmahSetupScreen({
    super.key,
    required this.controller,
    required this.onCreated,
  });

  final KhatmahController controller;
  final void Function(int khatmahId) onCreated;

  @override
  State<KhatmahSetupScreen> createState() => _KhatmahSetupScreenState();
}

class _KhatmahSetupScreenState extends State<KhatmahSetupScreen> {
  final name = TextEditingController();
  KhatmahType type = KhatmahType.reading;
  int? days = 30;
  int startSurah = 1;
  int startAyah = 1;
  bool reminder = true;
  int reminderMinute = 300;
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startOffset = widget.controller.positions.offsetOf(
      startSurah,
      startAyah,
    );
    final daily = days == null
        ? null
        : KhatmahPlan.distribute(startOffset: startOffset, days: days!);
    return Scaffold(
      appBar: AppBar(
        title: const Text('ختمة جديدة'),
        actions: [
          TextButton(
            onPressed: () => Navigator.maybePop(context),
            child: const Text('إلغاء'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
        children: [
          const SectionTitle('نوع الختمة'),
          ChoiceStrip(
            labels: const ['ختمة قراءة', 'ختمة استماع'],
            index: type.index,
            onChanged: (value) =>
                setState(() => type = KhatmahType.values[value]),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: name,
            decoration: const InputDecoration(
              labelText: 'اسم الختمة (اختياري)',
              border: OutlineInputBorder(),
            ),
          ),
          const SectionTitle('طريقة تحديد الختمة'),
          ChoiceStrip(
            labels: const ['تاريخ الانتهاء', 'بلا مدة'],
            index: days == null ? 1 : 0,
            onChanged: (value) => setState(() => days = value == 1 ? null : 30),
          ),
          if (days != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final option in const [7, 30, 60, 90])
                  ChoiceChip(
                    label: Text('${arabicNumber(option)} يومًا'),
                    selected: days == option,
                    onSelected: (_) => setState(() => days = option),
                  ),
              ],
            ),
          ],
          const SectionTitle('موضع البداية'),
          Panel(
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: startSurah,
                    items: [
                      for (var i = 1; i <= 114; i++)
                        DropdownMenuItem(
                          value: i,
                          child: Text(widget.controller.surahName(i)),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      startSurah = value ?? 1;
                      startAyah = 1;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 90,
                  child: TextFormField(
                    initialValue: '$startAyah',
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'الآية'),
                    onChanged: (value) =>
                        setState(() => startAyah = int.tryParse(value) ?? 1),
                  ),
                ),
              ],
            ),
          ),
          if (daily != null && daily.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Panel(
                color: context.tint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الورد اليومي',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: context.brand,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Muted(
                      'نحو ${arabicNumber(daily.first.length)} آية يوميًا، '
                      'من ${widget.controller.labelOf(daily.first.from)} '
                      'إلى ${widget.controller.labelOf(daily.first.to - 1)}',
                    ),
                    Muted(
                      '${arabicNumber(daily.length)} يومًا · '
                      'ينتهي ${dayLabel(DateTime.now().add(Duration(days: daily.length - 1)))}',
                    ),
                  ],
                ),
              ),
            ),
          const SectionTitle('التذكير اليومي'),
          Panel(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تذكير يومي'),
                  subtitle: const Text('واحد يجمع كل الختمات النشطة'),
                  value: reminder,
                  onChanged: (value) => setState(() => reminder = value),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_outlined),
                  title: const Text('وقت التذكير'),
                  trailing: Text(
                    timeLabel(reminderMinute),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: reminderMinute ~/ 60,
                        minute: reminderMinute % 60,
                      ),
                    );
                    if (picked == null) return;
                    setState(() =>
                        reminderMinute = picked.hour * 60 + picked.minute);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : _create,
            child: const Text('ابدأ الختمة'),
          ),
        ],
      ),
    );
  }

  Future<void> _create() async {
    setState(() => busy = true);
    final khatmah = await widget.controller.create(
      type: type,
      name: name.text,
      days: days,
      startSurah: startSurah,
      startAyah: startAyah,
      reminderEnabled: reminder,
      reminderMinute: reminderMinute,
    );
    if (!mounted) return;
    widget.onCreated(khatmah.id);
  }
}

class KhatmahDetailScreen extends StatelessWidget {
  const KhatmahDetailScreen({
    super.key,
    required this.controller,
    required this.khatmahId,
    this.onOpenReader,
  });

  final KhatmahController controller;
  final int khatmahId;
  final void Function(int surah, int ayah)? onOpenReader;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الختمة')),
    body: ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final view = controller.viewOf(khatmahId);
        if (view == null) {
          return const Padding(
            padding: EdgeInsets.all(17),
            child: EmptyPanel(
              icon: Icons.auto_stories_outlined,
              title: 'الختمة غير متاحة',
              detail: 'ربما حُذفت.',
            ),
          );
        }
        final khatmah = view.khatmah;
        final today = view.today;
        return ListView(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RiwaaColors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          khatmah.days == null
                              ? 'ختمة مفتوحة'
                              : 'ختمة ${arabicNumber(khatmah.days!)} يومًا',
                          style: const TextStyle(
                            color: RiwaaColors.gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${arabicNumber(view.current)} من ${arabicNumber(KhatmahPlan.totalAyahs)} آية',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'حتى ${controller.labelOf(view.current)}',
                          style: const TextStyle(
                            color: Color(0xFFCFE0D8),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'المتبقي ${arabicNumber(view.remaining)} آية'
                          '${view.remainingDays > 0 ? ' · ${arabicNumber(view.remainingDays)} يومًا' : ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 78,
                    height: 78,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: view.ratio,
                          strokeWidth: 6,
                          backgroundColor: Colors.white24,
                          color: RiwaaColors.gold,
                        ),
                        Text(
                          percentLabel(view.ratio),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Text(
                        'ورد اليوم',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Muted(
                        view.schedule.isEmpty
                            ? 'بلا جدول'
                            : 'اليوم ${arabicNumber(view.elapsed + 1)} من ${arabicNumber(view.schedule.length)}',
                      ),
                    ],
                  ),
                  if (today == null)
                    const Muted('لا يوجد جدول لهذه الختمة. سجّلي تقدمك يدويًا.')
                  else ...[
                    const SizedBox(height: 4),
                    Muted(
                      'من ${controller.labelOf(today.from)} إلى ${controller.labelOf(today.to - 1)}',
                    ),
                    const SizedBox(height: 4),
                    Muted(
                      '${arabicNumber(today.length)} آية',
                      color: context.brand,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => onOpenReader?.call(
                            khatmah.startSurah,
                            khatmah.startAyah,
                          ),
                          child: const Text('افتحي المصحف'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: today == null
                              ? null
                              : () => controller.completeToday(khatmah.id),
                          child: const Text('أكملت الورد'),
                        ),
                      ),
                    ],
                  ),
                  if (view.late)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Panel(
                        color: RiwaaColors.gold.withValues(alpha: .15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أنت متأخرة ${arabicNumber(view.lag)} آية عن الجدول',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Muted(
                              'يمكن إعادة توزيع المتبقي على ${arabicNumber(view.remainingDays)} يومًا. لا يُطبَّق إلا بموافقتك.',
                            ),
                            TextButton(
                              onPressed: () =>
                                  controller.applyRedistribution(khatmah.id),
                              child: const Text('أعيدي توزيع المتبقي'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تسجيل تقدم يدوي',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  _ManualProgress(
                    onPick: (surah, ayah) => controller.recordManual(
                      khatmah.id,
                      surah: surah,
                      ayah: ayah,
                    ),
                    name: controller.surahName,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'سجل التقدم',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  for (final entry in view.log.take(6))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(child: Muted(controller.labelOf(entry.offset))),
                          Muted(
                            '${_sourceLabel(entry.source)} · ${dayLabel(entry.updatedAt)}',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Panel(
              child: Column(
                children: [
                  _DetailRow('البداية', dayLabel(khatmah.createdAt)),
                  if (khatmah.days != null)
                    _DetailRow(
                      'الانتهاء',
                      dayLabel(
                        khatmah.createdAt.add(Duration(days: khatmah.days!)),
                      ),
                    ),
                  if (today != null)
                    _DetailRow(
                      'الورد اليومي',
                      '${arabicNumber(today.length)} آية',
                    ),
                  _DetailRow('النوع', 'ختمة ${khatmah.type.label}'),
                  _DetailRow(
                    'التذكير',
                    khatmah.reminderEnabled
                        ? timeLabel(khatmah.reminderMinute)
                        : 'مغلق',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (khatmah.status == KhatmahStatus.active)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => controller.pause(khatmah.id),
                      child: const Text('إيقاف مؤقت'),
                    ),
                  )
                else if (khatmah.status == KhatmahStatus.paused)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => controller.resume(khatmah.id),
                      child: const Text('استئناف'),
                    ),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => controller.restart(khatmah.id),
                    child: const Text('إعادة الختمة'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

String _sourceLabel(String source) => switch (source) {
  'reading' => 'قراءة',
  'listening' => 'استماع',
  'portion' => 'ورد',
  'start' => 'البداية',
  _ => 'يدوي',
};

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Muted(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _ManualProgress extends StatefulWidget {
  const _ManualProgress({required this.onPick, required this.name});
  final void Function(int surah, int ayah) onPick;
  final String Function(int surah) name;
  @override
  State<_ManualProgress> createState() => _ManualProgressState();
}

class _ManualProgressState extends State<_ManualProgress> {
  int surah = 1;
  int ayah = 1;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: DropdownButton<int>(
          isExpanded: true,
          value: surah,
          items: [
            for (var i = 1; i <= 114; i++)
              DropdownMenuItem(value: i, child: Text(widget.name(i))),
          ],
          onChanged: (value) => setState(() {
            surah = value ?? 1;
            ayah = 1;
          }),
        ),
      ),
      const SizedBox(width: 8),
      SizedBox(
        width: 80,
        child: TextFormField(
          initialValue: '$ayah',
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'الآية'),
          onChanged: (value) => ayah = int.tryParse(value) ?? 1,
        ),
      ),
      const SizedBox(width: 8),
      IconButton.filled(
        tooltip: 'سجّلي التقدم',
        onPressed: () => widget.onPick(surah, ayah),
        icon: const Icon(Icons.check),
      ),
    ],
  );
}
