import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/hijri_date.dart';
import '../../core/theme/riwaa_theme.dart';
import '../theme/app_theme.dart';
import '../../core/widgets/riwaa_widgets.dart';
import '../../features/azkar/domain/azkar_repository.dart';
import '../../features/azkar/presentation/azkar_state.dart';
import '../../features/audio/presentation/audio_controller.dart';
import '../../features/khatmah/domain/khatmah_plan.dart';
import '../../features/khatmah/presentation/khatmah_controller.dart';
import '../../features/prayer_times/domain/prayer_times_repository.dart';
import '../../features/prayer_times/presentation/prayer_controller.dart';
import '../../features/prayer_times/presentation/prayer_times_screen.dart'
    show formatTime12;
import '../../features/quran/domain/quran_repository.dart';
import '../../features/quran/presentation/reading_state.dart';
import '../../features/quran/presentation/quran_screens.dart';

/// الرئيسية كما في التصميم المعتمد: ترحيب وتاريخ هجري، بطاقة المواقيت،
/// الختمة، الصوتيات والسيرة، ثم تابع التلاوة وأذكار الوقت وآية اليوم.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.prayers,
    required this.reading,
    this.khatmah,
    this.quran,
    this.audio,
    this.azkar,
    this.azkarState,
  });

  final PrayerController prayers;
  final ReadingState reading;
  final KhatmahController? khatmah;
  final QuranRepository? quran;
  final AudioController? audio;
  final AzkarRepository? azkar;
  final AzkarState? azkarState;

  /// آيات مختارة تدور مع اليوم، ونصها يُقرأ من ملف المصحف نفسه.
  static const _dailyVerses = <(int, int)>[
    (21, 107),
    (2, 286),
    (13, 28),
    (94, 5),
    (39, 53),
    (65, 3),
    (29, 45),
  ];

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح النور';
    if (hour < 17) return 'طاب يومك';
    return 'مساء النور';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Header(greeting: _greeting),
          const SizedBox(height: 14),
          _prayerCard(context),
          const SizedBox(height: 12),
          if (khatmah != null) _khatmahCard(context),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _audioCard(context)),
              const SizedBox(width: 10),
              Expanded(child: _seerahCard(context)),
            ],
          ),
          const SizedBox(height: 12),
          _readingRow(context),
          const SizedBox(height: 10),
          _azkarRow(context),
          const SizedBox(height: 12),
          _verseCard(context),
          const SizedBox(height: 12),
          _quickGrid(context),
        ],
      ),
    ),
  );

  // ——— المواقيت ———
  Widget _prayerCard(BuildContext context) => ListenableBuilder(
    listenable: prayers,
    builder: (context, _) {
      final data = prayers.snapshot;
      final next = data?.nextPrayer;
      return Panel(
        border: RiwaaColors.gold.withValues(alpha: .5),
        onTap: () => context.push('/prayer'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text(
                  'المواقيت',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Muted(
                      data?.location ?? 'لم يُحدّد الموقع',
                      maxLines: 1,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_left, size: 16),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final prayer in Prayer.values)
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            data?.times[prayer] == null
                                ? '–'
                                : formatTime12(data!.times[prayer]!),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: prayer == next
                                  ? RiwaaColors.gold
                                  : context.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Muted(
                            prayerLabels[prayer]!,
                            align: TextAlign.center,
                            color: prayer == next ? RiwaaColors.gold : null,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (data != null) ...[
              const SizedBox(height: 8),
              Divider(color: context.line, height: 12),
              Muted(
                next == null
                    ? 'اضبط الموقع لعرض المواقيت'
                    : 'الصلاة القادمة · ${prayerLabels[next]} '
                          '${formatTime12(data.nextTime!)}'
                          '${data.countdown == null ? '' : ' بعد ${_arabicDigits(data.countdown!)}'}'
                          '${data.isTomorrow ? ' · غدًا' : ''}',
                align: TextAlign.center,
              ),
            ],
          ],
        ),
      );
    },
  );

  static String _arabicDigits(String value) => value.replaceAllMapped(
    RegExp('[0-9]'),
    (match) => arabicNumber(int.parse(match[0]!)),
  );

  // ——— الختمة ———
  Widget _khatmahCard(BuildContext context) {
    final controller = khatmah!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final active = controller.active;
        if (active.isEmpty) {
          return Panel(
            onTap: () => context.push('/quran/khatmah'),
            child: const Row(
              children: [
                IconChip(Icons.menu_book_outlined, bronze: true),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ختمتي',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Muted('ابدأ ختمة جديدة من هنا'),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, size: 16),
              ],
            ),
          );
        }
        final khatmah = active.first;
        final view = controller.viewOf(khatmah.id);
        if (view == null) return const SizedBox.shrink();
        final percent = (view.ratio * 100).round();
        final page = controller.pageOf(view.current);
        return Panel(
          border: RiwaaColors.gold.withValues(alpha: .5),
          onTap: () => context.push('/quran/khatmah/detail?id=${khatmah.id}'),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ختمتي',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: RiwaaColors.gold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.usesPages
                          ? '${arabicNumber(page)} من ${arabicNumber(604)} صفحة'
                          : '${arabicNumber(view.current)} من '
                                '${arabicNumber(KhatmahPlan.totalAyahs)} آية',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Muted(
                      view.today == null
                          ? 'لا ورد اليوم بعد'
                          : controller.usesPages
                          ? 'ورد اليوم ${arabicNumber(controller.pagesBetween(view.today!.from, view.today!.to))} صفحة'
                          : 'ورد اليوم ${arabicNumber(view.today!.length)} آية',
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => context.push(
                        '/quran/khatmah/detail?id=${khatmah.id}',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        textStyle: const TextStyle(fontSize: 12.5),
                      ),
                      child: const Text('متابعة القراءة'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 66,
                height: 66,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 66,
                      height: 66,
                      child: CircularProgressIndicator(
                        value: view.ratio,
                        strokeWidth: 6,
                        backgroundColor: context.line,
                        color: RiwaaColors.gold,
                      ),
                    ),
                    Text(
                      '$percent٪',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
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

  // ——— الصوتيات والسيرة ———
  Widget _audioCard(BuildContext context) {
    final controller = audio;
    if (controller == null) {
      return _halfCard(
        context,
        icon: Icons.headphones_outlined,
        title: 'الصوتيات',
        subtitle: 'تلاوة القرآن',
        ratio: 0,
        onTap: () => context.push('/quran/audio'),
      );
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final has = controller.hasTrack;
        final duration = controller.duration?.inSeconds ?? 0;
        final ratio = has && duration > 0
            ? (controller.position.inSeconds / duration).clamp(0.0, 1.0)
            : 0.0;
        return _halfCard(
          context,
          icon: Icons.headphones_outlined,
          title: 'الصوتيات',
          subtitle: has ? controller.surahLabel : 'تلاوة القرآن',
          ratio: ratio.toDouble(),
          caption: has
              ? '${_clock(controller.position)} من ${_clock(controller.duration)}'
              : null,
          onTap: () => context.push('/quran/audio'),
        );
      },
    );
  }

  static String _clock(Duration? value) {
    if (value == null) return '–';
    final minutes = value.inMinutes;
    final seconds = value.inSeconds % 60;
    return '${arabicNumber(minutes)}:${seconds.toString().padLeft(2, '0')}';
  }

  Widget _seerahCard(BuildContext context) => _halfCard(
    context,
    icon: Icons.auto_stories_outlined,
    title: 'السيرة النبوية',
    subtitle: 'المراحل والأحداث',
    ratio: 0,
    onTap: () => context.push('/seerah'),
  );

  Widget _halfCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required double ratio,
    String? caption,
    required VoidCallback onTap,
  }) => Panel(
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: IconChip(icon, bronze: true),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        Muted(subtitle),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 4,
            backgroundColor: context.line,
            color: RiwaaColors.gold,
          ),
        ),
        const SizedBox(height: 4),
        Muted(caption ?? ' ', align: TextAlign.end),
      ],
    ),
  );

  // ——— تابع التلاوة ———
  Widget _readingRow(BuildContext context) => ListenableBuilder(
    listenable: reading,
    builder: (context, _) {
      final last = reading.last;
      final page = quran?.page(last);
      return _actionRow(
        context,
        icon: Icons.menu_book_outlined,
        title: 'تابع التلاوة',
        subtitle: last == null
            ? 'لم تُسجَّل قراءة بعد'
            : '${page?.title ?? 'المصحف'} · صفحة ${arabicNumber(_pageNumber(last))}',
        action: last == null ? 'ابدأ' : 'اقرأ',
        onTap: last == null ? null : () => context.push(readerUri(last)),
      );
    },
  );

  static int _pageNumber(String? pageId) {
    if (pageId == null) return 0;
    if (pageId.startsWith('p')) {
      return int.tryParse(pageId.substring(1)) ?? 0;
    }
    return 0;
  }

  // ——— أذكار الوقت ———
  Widget _azkarRow(BuildContext context) {
    final repository = azkar;
    final state = azkarState;
    if (repository == null || state == null) {
      return _actionRow(
        context,
        icon: Icons.favorite_border,
        title: 'الأذكار',
        subtitle: 'أذكار الصباح والمساء',
        action: 'ابدأ',
        onTap: () => context.push('/adhkar'),
      );
    }
    final isEvening = DateTime.now().hour >= 15;
    final category = repository.categories().where(
      (c) => c.title.contains(isEvening ? 'المساء' : 'الصباح'),
    ).firstOrNull;
    if (category == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final done = state.doneIn(category.id).length;
        return _actionRow(
          context,
          icon: Icons.favorite_border,
          title: isEvening ? 'أذكار المساء' : 'أذكار الصباح',
          subtitle:
              '${arabicNumber(done)} من ${arabicNumber(category.count)} · '
              '${isEvening ? 'تُقال بعد العصر' : 'تُقال بعد الفجر'}',
          action: done == 0 ? 'ابدأ' : 'تابع',
          onTap: () => context.push(
            Uri(
              path: '/adhkar/counter',
              queryParameters: {'category': category.id},
            ).toString(),
          ),
        );
      },
    );
  }

  Widget _actionRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String action,
    VoidCallback? onTap,
  }) => Panel(
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Row(
      children: [
        IconChip(icon),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Muted(subtitle),
            ],
          ),
        ),
        Muted(action, color: RiwaaColors.gold),
        const Icon(Icons.chevron_left, size: 16),
      ],
    ),
  );

  // ——— آية اليوم ———
  Widget _verseCard(BuildContext context) {
    final repository = quran;
    if (repository == null) return const SizedBox.shrink();
    final index =
        (DateTime.now().difference(DateTime(2026)).inDays) %
        _dailyVerses.length;
    final (surah, ayah) = _dailyVerses[index.abs()];
    final page = repository.page('s$surah');
    final verse = page?.ayahs
        .where((a) => a.number == ayah)
        .map((a) => a.verse)
        .firstOrNull;
    if (verse == null) return const SizedBox.shrink();
    return Panel(
      border: RiwaaColors.gold.withValues(alpha: .45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'آية اليوم',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Muted(
                '${repository.surahName(surah)} · ${arabicNumber(ayah)}',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            verse,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: AppFonts.quran,
              fontSize: 20,
              height: 2,
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: context.line, height: 10),
          InkWell(
            onTap: () => context.push(readerUri('s$surah')),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Muted('اقرأ في المصحف', color: RiwaaColors.gold),
                  const Icon(Icons.chevron_left, size: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ——— الأزرار السريعة ———
  Widget _quickGrid(BuildContext context) {
    final items = <(IconData, String, String, bool)>[
      (Icons.insights_outlined, 'إحصائيات', '/statistics', true),
      (Icons.menu_book_outlined, 'الختمة', '/quran/khatmah', false),
      (Icons.explore_outlined, 'القبلة', '/qibla', true),
      (Icons.blur_circular_outlined, 'السبحة', '/tasbeeh', false),
    ];
    return Row(
      children: [
        for (final item in items) ...[
          Expanded(
            child: Panel(
              onTap: () => context.push(item.$3),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Column(
                children: [
                  Icon(item.$1, size: 20, color: context.brand),
                  const SizedBox(height: 6),
                  Muted(item.$2, align: TextAlign.center),
                ],
              ),
            ),
          ),
          if (item != items.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.greeting});
  final String greeting;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          _RoundIcon(
        icon: Icons.notifications_none,
        tooltip: 'الإشعارات',
        onTap: () => context.push('/notifications'),
        dot: true,
      ),
          const SizedBox(width: 8),
          _RoundIcon(
            icon: Icons.settings_outlined,
            tooltip: 'الإعدادات',
            onTap: () => context.push('/settings'),
          ),
          const Spacer(),
          Flexible(
            child: Muted(
              hijriWithWeekday(DateTime.now()),
              align: TextAlign.end,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              greeting,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: context.brand,
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.favorite, size: 14, color: RiwaaColors.gold),
        ],
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Muted('طاب يومك بالذكر'),
      ),
    ],
  );
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.dot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          side: BorderSide(color: context.line),
          shape: const CircleBorder(),
        ),
      ),
      if (dot)
        PositionedDirectional(
          top: 8,
          start: 10,
          child: Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: RiwaaColors.gold,
              shape: BoxShape.circle,
            ),
          ),
        ),
    ],
  );
}
