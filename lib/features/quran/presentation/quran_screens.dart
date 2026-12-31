import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'mushaf_view.dart';
import 'reading_preferences.dart';
import '../../../core/text_search.dart';
import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../../statistics/presentation/reading_tracker.dart';
import '../data/tanzil_repository.dart';
import '../domain/quran_repository.dart';
import 'reading_state.dart';

String readerUri(String? id) => Uri(
  path: '/quran/reader',
  queryParameters: id == null ? null : {'page': id},
).toString();

class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({
    super.key,
    required this.repository,
    required this.reading,
  });
  final QuranRepository? repository;
  final ReadingState reading;
  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen> {
  int tab = 0;
  String query = '';
  bool saved = false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.reading,
    builder: (context, _) {
      const sections = ['السور', 'الأجزاء', 'الأحزاب', 'الصفحات', 'الآيات'];
      final repo = widget.repository;
      final needle = searchKey(query);
      final entries = repo == null
          ? <QuranIndexEntry>[]
          : saved
          ? [
              for (final id in widget.reading.bookmarks.toList().reversed)
                if (repo.page(id) case final page?)
                  QuranIndexEntry(page.title, id),
            ]
          : tab == 4
          ? repo.searchAyahs(query)
          : repo.index(QuranIndexKind.values[tab]);
      final results =
          (tab == 4 && !saved
                  ? entries
                  : entries.where((entry) {
                      final label = searchKey(entry.label);
                      return label.contains(needle) ||
                          entry.pageId.substring(1) == needle;
                    }))
              .toList();
      final last = widget.reading.last;
      final header = [
        Text(
          'فهرس السور',
          style: context.ui.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Muted(
          repo == null
              ? 'تصفّح السور والأجزاء والأحزاب والصفحات'
              : '${arabicNumber(repo.index(QuranIndexKind.surah).length)} سورة'
                    ' · ${arabicNumber(repo.index(QuranIndexKind.juz).length)} جزءًا',
        ),
        const SizedBox(height: 12),
        SearchBox(
          label: tab == 4 && !saved
              ? 'ابحث عن عبارة في الآيات'
              : 'ابحث في الفهرس',
          onChanged: (value) => setState(() => query = value),
        ),
        const SizedBox(height: 8),
        ChoiceStrip(
          labels: sections,
          index: saved ? -1 : tab,
          onChanged: (value) => setState(() {
            tab = value;
            saved = false;
          }),
        ),
        const SizedBox(height: 10),
        RowPanel(
          icon: Icons.bookmark_border,
          title: 'متابعة القراءة',
          subtitle: repo?.page(last)?.id == last && last != null
              ? repo?.page(last)?.title
              : 'لا يوجد موضع محفوظ',
          bronze: true,
          onTap: last == null ? null : () => context.push(readerUri(last)),
        ),
        const SizedBox(height: 8),
        RowPanel(
          icon: Icons.menu_book_outlined,
          title: 'فتح القارئ',
          onTap: repo == null ? null : () => context.push(readerUri(null)),
        ),
        const SizedBox(height: 8),
        RowPanel(
          icon: saved ? Icons.favorite : Icons.favorite_border,
          title: 'العلامات والمفضلة',
          onTap: () => setState(() => saved = !saved),
        ),
        SectionTitle(saved ? 'العلامات والمفضلة' : sections[tab]),
        if (results.isEmpty)
          EmptyPanel(
            icon: Icons.list_alt_outlined,
            title: repo == null
                ? 'تعذّر تحميل المصحف'
                : saved && needle.isEmpty
                ? 'لا توجد علامات محفوظة'
                : tab == 4 && needle.length < 3
                ? 'ابدئي بكتابة ٣ حروف عربية'
                : 'لا توجد نتائج',
            detail: repo == null
                ? 'تأكدي من ملفات النص وأعيدي تشغيل التطبيق.'
                : 'يمكن البحث دون تشكيل.',
          ),
      ];
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 574),
          child: ListView.builder(
            key: const PageStorageKey('quran-index'),
            padding: const EdgeInsets.fromLTRB(17, 10, 17, 22),
            itemCount: header.length + results.length,
            itemBuilder: (context, i) {
              if (i < header.length) return header[i];
              final entry = results[i - header.length];
              final isLast = entry.pageId == last;
              final pageNumber = entry.pageId.startsWith('p')
                  ? entry.pageId.substring(1)
                  : null;
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Panel(
                  color: isLast ? context.tint : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  onTap: () => context.push(readerUri(entry.pageId)),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isLast
                              ? RiwaaColors.green
                              : Colors.transparent,
                          border: Border.all(
                            color: isLast ? RiwaaColors.green : context.line,
                          ),
                        ),
                        child: Text(
                          arabicNumber(i - header.length + 1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isLast
                                ? Colors.white
                                : RiwaaColors.gold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (entry.detail != null) Muted(entry.detail!),
                          ],
                        ),
                      ),
                      if (pageNumber != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: Muted(
                            '${arabicNumber(int.parse(pageNumber))} صفحة',
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({
    super.key,
    required this.repository,
    required this.pageId,
    required this.settings,
    required this.reading,
  });
  final QuranRepository? repository;
  final String? pageId;
  final ReadingPreferences settings;
  final ReadingState reading;
  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  @override
  void initState() {
    super.initState();
    _remember();
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen old) {
    super.didUpdateWidget(old);
    if (old.pageId != widget.pageId || old.repository != widget.repository) {
      _remember();
    }
  }

  void _remember() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (widget.repository?.page(widget.pageId) case final page? when mounted) {
      widget.reading.opened(page.id);
    }
  });

  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final page = repo?.page(widget.pageId);
    if (page == null) {
      return const RiwaaPage(
        title: 'المصحف',
        children: [
          EmptyPanel(
            icon: Icons.menu_book_outlined,
            title: 'تعذّر فتح النص',
            detail: 'ارجعي للفهرس واختاري موضعًا متاحًا.',
          ),
        ],
      );
    }
    if (widget.settings.mushaf && repo!.page('p604') != null) {
      return MushafView(
        key: ValueKey(widget.pageId),
        repository: repo,
        pageId: widget.pageId,
        settings: widget.settings,
        reading: widget.reading,
        onList: (number, moved) {
          widget.settings.mushaf = false;
          if (moved) context.replace(readerUri('p$number'));
        },
      );
    }
    final ayahs = page.ayahs.toList(growable: false);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 574),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 8),
          child: Column(
            children: [
              Panel(
                border: RiwaaColors.gold,
                color: context.tint,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: context.brand,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'عرض المصحف',
                      icon: const Icon(Icons.menu_book_outlined),
                      onPressed: () => widget.settings.mushaf = true,
                    ),
                    ListenableBuilder(
                      listenable: widget.reading,
                      builder: (context, _) {
                        final marked = widget.reading.bookmarks.contains(
                          page.id,
                        );
                        return IconButton(
                          tooltip: marked
                              ? 'إزالة علامة القراءة'
                              : 'حفظ علامة قراءة',
                          icon: Icon(
                            marked ? Icons.bookmark : Icons.bookmark_border,
                          ),
                          onPressed: () => widget.reading.toggle(page.id),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Panel(
                  border: RiwaaColors.gold,
                  padding: const EdgeInsets.all(3),
                  child: Panel(
                    border: RiwaaColors.gold,
                    padding: EdgeInsets.zero,
                    child: ReadingTracker(
                      key: ValueKey('read-${page.id}'),
                      ayahCount: ayahs.length,
                      onRead: () => widget.reading.onRead?.call(
                        [for (final a in ayahs) a.offset],
                        [
                          for (final a in ayahs)
                            if (repo!.page('s${a.surah}')?.ayahs.last.offset ==
                                a.offset)
                              a.surah,
                        ],
                      ),
                      child: ListenableBuilder(
                      listenable: widget.settings,
                      builder: (context, _) => ListView.separated(
                        key: ValueKey(page.id),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        itemCount: ayahs.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 8, color: context.line),
                        itemBuilder: (context, i) {
                          final ayah = ayahs[i];
                          final showSurah =
                              !page.id.startsWith('s') &&
                              (i == 0 || ayahs[i - 1].surah != ayah.surah);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (showSurah)
                                SectionTitle(
                                  'سورة ${repo!.surahName(ayah.surah)}',
                                ),
                              if (ayah.opening case final opening?)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    opening,
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Amiri Quran',
                                      fontSize:
                                          widget.settings.readingSize * .93,
                                      height: 1.92,
                                      color: context.brand,
                                    ),
                                  ),
                                ),
                              Text(
                                ayah.verse,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Amiri Quran',
                                  fontSize: widget.settings.readingSize,
                                  height: 1.92,
                                ),
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  onPressed: () {
                                    final id = 'a${ayah.offset + 1}';
                                    widget.reading.opened(id);
                                    if (!widget.reading.bookmarks.contains(
                                      id,
                                    )) {
                                      widget.reading.toggle(id);
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('حُفظ موضع الآية'),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'آية ${arabicNumber(ayah.number)}',
                                    semanticsLabel:
                                        'حفظ موضع الآية ${arabicNumber(ayah.number)}',
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Panel(
                padding: const EdgeInsets.all(2),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'السابق',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: page.previousId == null
                          ? null
                          : () => context.replace(readerUri(page.previousId)),
                    ),
                    Expanded(
                      child: Muted(
                        '${arabicNumber(ayahs.length)} آية',
                        align: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      tooltip: 'التالي',
                      icon: const Icon(Icons.chevron_left),
                      onPressed: page.nextId == null
                          ? null
                          : () => context.replace(readerUri(page.nextId)),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  if (!await launchUrl(Uri.parse(TanzilRepository.download)) &&
                      context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text(TanzilRepository.download)),
                    );
                  }
                },
                child: const Text(
                  TanzilRepository.attribution,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
