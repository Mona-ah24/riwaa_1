import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/riwaa_theme.dart';
import '../../core/widgets/link_card.dart';
import '../../core/widgets/riwaa_widgets.dart';
import '../../features/khatmah/domain/khatmah_plan.dart';
import '../../features/khatmah/presentation/khatmah_controller.dart';
import '../../features/prayer_times/domain/prayer_times_repository.dart';
import '../../features/prayer_times/presentation/prayer_controller.dart';
import '../../features/prayer_times/presentation/prayer_times_screen.dart';
import '../../features/quran/presentation/quran_screens.dart';
import '../../features/quran/presentation/reading_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.prayers,
    required this.reading,
    this.khatmah,
  });

  final PrayerController prayers;
  final ReadingState reading;
  final KhatmahController? khatmah;

  /// بطاقة الختمة النشطة: النسبة والورد اليومي ومتابعة القراءة.
  Widget _khatmahCard(BuildContext context) {
    final controller = khatmah;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final active = controller.active;
        if (active.isEmpty) return const SizedBox.shrink();
        final khatmah = active.first;
        final view = controller.viewOf(khatmah.id);
        if (view == null) return const SizedBox.shrink();
        final percent = arabicNumber((view.ratio * 100).round());
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Panel(
            border: RiwaaColors.gold,
            onTap: () =>
                context.push('/quran/khatmah/detail?id=${khatmah.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'ختمتي',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: RiwaaColors.gold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Muted(
                        khatmah.name,
                        align: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${arabicNumber(view.current)} من ${arabicNumber(KhatmahPlan.totalAyahs)} آية · $percent٪',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: view.ratio,
                    minHeight: 6,
                    backgroundColor: context.line,
                    color: RiwaaColors.gold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Muted(
                        view.today == null
                            ? 'المتبقي ${arabicNumber(view.remaining)} آية'
                            : 'ورد اليوم ${arabicNumber(view.today!.length)} آية',
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push(
                        '/quran/khatmah/detail?id=${khatmah.id}',
                      ),
                      child: const Text('متابعة القراءة'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: SvgPicture.asset(
            'assets/branding/riwaa-4-leaf-2b22878c.svg',
            semanticsLabel: 'شعار رِواء',
          ),
        ),
        title: const Text('رِواء'),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListenableBuilder(
            listenable: prayers,
            builder: (context, _) {
              final data = prayers.snapshot;
              final next = prayerLabels[data?.nextPrayer];
              final time = data?.nextTime == null
                  ? ''
                  : formatTime12(data!.nextTime!);
              final countdown = data?.countdown?.replaceAllMapped(
                RegExp('[0-9]'),
                (match) => arabicNumber(int.parse(match[0]!)),
              );
              return LinkCard(
                icon: Icons.schedule_outlined,
                title: 'الصلاة القادمة',
                subtitle: next == null
                    ? 'اضبطي الموقع لعرض المواقيت'
                    : '$next · $time${countdown == null ? '' : ' · متبقي $countdown'}${data!.isTomorrow ? ' · غدًا' : ''}${data.cached ? ' · محفوظة' : ''}',
                path: '/prayer',
              );
            },
          ),
          const SizedBox(height: 12),
          _khatmahCard(context),
          TileGrid(
            tiles: [
              FeatureTile(
                icon: Icons.headphones_outlined,
                title: 'الصوتيات',
                subtitle: 'تلاوة القرآن',
                bronze: true,
                onTap: () => context.push('/quran/audio'),
              ),
              FeatureTile(
                icon: Icons.auto_stories_outlined,
                title: 'ختمتي',
                subtitle: 'ختمات القراءة والاستماع',
                onTap: () => context.push('/quran/khatmah'),
              ),
              FeatureTile(
                icon: Icons.menu_book_outlined,
                title: 'السيرة النبوية',
                subtitle: 'المراحل والأحداث',
                onTap: () => context.push('/seerah'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const LinkCard(
            icon: Icons.menu_book_outlined,
            title: 'المصحف',
            path: '/quran',
          ),
          const SizedBox(height: 12),
          const LinkCard(
            icon: Icons.auto_awesome_outlined,
            title: 'الأذكار والأدعية',
            path: '/adhkar',
          ),
          const SizedBox(height: 12),
          const LinkCard(
            icon: Icons.blur_circular_outlined,
            title: 'السبحة',
            path: '/tasbeeh',
          ),
          const SizedBox(height: 12),
          const LinkCard(
            icon: Icons.schedule_outlined,
            title: 'مواقيت الصلاة',
            path: '/prayer',
          ),
          const SizedBox(height: 12),
          const LinkCard(
            icon: Icons.explore_outlined,
            title: 'اتجاه القبلة',
            path: '/qibla',
            push: true,
          ),
          const SizedBox(height: 12),
          const LinkCard(
            icon: Icons.insights_outlined,
            title: 'إحصائياتي',
            path: '/statistics',
            push: true,
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: reading,
            builder: (context, _) {
              final last = reading.last;
              return LinkCard(
                icon: Icons.bookmark_outline,
                title: 'متابعة القراءة',
                subtitle: last == null
                    ? 'لا يوجد موضع محفوظ'
                    : 'افتحي آخر موضع',
                path: last == null ? null : readerUri(last),
              );
            },
          ),
        ],
      ),
    );
  }
}
