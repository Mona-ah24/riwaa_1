import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../../statistics/presentation/reading_tracker.dart';
import '../data/tanzil_repository.dart';
import '../domain/quran_repository.dart';
import 'qcf_page.dart';
import 'reading_preferences.dart';
import 'reading_state.dart';

/// تحت RTL: ‏false تعني أن السحب لليمين يفتح الصفحة التالية.
const mushafReverse = false;

/// رقم صفحة المصحف التي تبدأ عندها المعرّفات s وj وh وp وa.
int mushafPageOf(QuranRepository repo, String? id) {
  final target = repo.page(id);
  if (target == null) return 1;
  final offset = target.ayahs.first.offset;
  var low = 1, high = 604;
  while (low < high) {
    final mid = (low + high + 1) ~/ 2;
    if (repo.page('p$mid')!.ayahs.first.offset <= offset) {
      low = mid;
    } else {
      high = mid - 1;
    }
  }
  return low;
}

class MushafView extends StatefulWidget {
  const MushafView({
    super.key,
    required this.repository,
    required this.pageId,
    required this.settings,
    required this.reading,
    required this.onList,
  });
  final QuranRepository repository;
  final String? pageId;
  final ReadingPreferences settings;
  final ReadingState reading;
  final void Function(int page, bool moved) onList;
  @override
  State<MushafView> createState() => _MushafViewState();
}

class _MushafViewState extends State<MushafView> {
  late final int _first = mushafPageOf(widget.repository, widget.pageId);
  late int _page = _first;
  late final _controller = PageController(initialPage: _first - 1);
  late int? _marked = widget.pageId?.startsWith('a') ?? false
      ? widget.repository.page(widget.pageId)?.ayahs.first.offset
      : null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _juzOf(int offset) {
    var juz = 1;
    while (juz < 30 &&
        widget.repository.page('j${juz + 1}')!.ayahs.first.offset <= offset) {
      juz++;
    }
    return juz;
  }

  Widget _pageBody(int number, List<QuranAyah> ayahs) {
    final amiri = _PageText(
      repository: widget.repository,
      ayahs: ayahs,
      size: widget.settings.readingSize,
      marked: _marked,
      onAyah: _ayah,
    );
    final layout = widget.repository.printed;
    if (!widget.settings.madani || layout == null || !layout.fontsAvailable) {
      return amiri;
    }
    return QcfPage(
      key: ValueKey('qcf$number'),
      layout: layout,
      number: number,
      repository: widget.repository,
      ayahs: ayahs,
      juz: _juzOf(ayahs.first.offset),
      marked: _marked,
      onAyah: _ayah,
      fallback: amiri,
    );
  }

  Future<void> _jump() async {
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .6,
          child: ListView(
            children: [
              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'رقم الصفحة (١ إلى ٦٠٤)',
                ),
                onSubmitted: (value) {
                  // يقبل الأرقام العربية واللاتينية.
                  final latin = value.replaceAllMapped(
                    RegExp('[٠-٩]'),
                    (m) => '${m[0]!.codeUnitAt(0) - 0x660}',
                  );
                  final n = int.tryParse(latin.trim());
                  if (n != null && n >= 1 && n <= 604) {
                    Navigator.pop(context, 'p$n');
                  }
                },
              ),
              for (final (title, kind) in const [
                ('السور', QuranIndexKind.surah),
                ('الأجزاء', QuranIndexKind.juz),
              ])
                ExpansionTile(
                  title: Text(title),
                  children: [
                    for (final entry in widget.repository.index(kind))
                      ListTile(
                        title: Text(entry.label),
                        onTap: () => Navigator.pop(context, entry.pageId),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    if (id == null || !mounted) return;
    _controller.jumpToPage(mushafPageOf(widget.repository, id) - 1);
  }

  Future<void> _ayah(QuranAyah ayah) async {
    final id = 'a${ayah.offset + 1}';
    setState(() => _marked = ayah.offset);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.bookmark_add_outlined),
          title: Text('حفظ موضع الآية ${arabicNumber(ayah.number)}'),
          onTap: () {
            widget.reading.opened(id);
            if (!widget.reading.bookmarks.contains(id)) {
              widget.reading.toggle(id);
            }
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: PageView.builder(
          controller: _controller,
          reverse: mushafReverse,
          allowImplicitScrolling: true,
          itemCount: 604,
          onPageChanged: (i) {
            setState(() => _page = i + 1);
            widget.reading.opened('p${i + 1}');
          },
          itemBuilder: (context, i) {
            final ayahs = widget.repository.page('p${i + 1}')!.ayahs.toList();
            final text = ListenableBuilder(
              listenable: widget.settings,
              builder: (context, _) => _pageBody(i + 1, ayahs),
            );
            // المؤقّت للصفحة الظاهرة فقط، لا للمجاورة.
            if (i + 1 != _page) return text;
            return ReadingTracker(
              key: ValueKey(i),
              ayahCount: ayahs.length,
              onRead: () => widget.reading.onRead?.call(
                [for (final a in ayahs) a.offset],
                [
                  for (final a in ayahs)
                    if (widget.repository
                            .page('s${a.surah}')
                            ?.ayahs
                            .last
                            .offset ==
                        a.offset)
                      a.surah,
                ],
              ),
              child: text,
            );
          },
        ),
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'قائمة آيات',
            icon: const Icon(Icons.view_list_outlined),
            onPressed: () => widget.onList(_page, _page != _first),
          ),
          Expanded(
            child: TextButton(
              onPressed: _jump,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'صفحة ${arabicNumber(_page)}',
                    semanticsLabel: 'صفحة ${arabicNumber(_page)}، انتقال',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Muted(
                    'الجزء ${arabicNumber(_juzOf(widget.repository.page('p$_page')!.ayahs.first.offset))} من ${arabicNumber(30)}',
                    align: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          ListenableBuilder(
            listenable: widget.reading,
            builder: (context, _) {
              final marked = widget.reading.bookmarks.contains('p$_page');
              return TextButton.icon(
                onPressed: () => widget.reading.toggle('p$_page'),
                icon: Icon(
                  marked ? Icons.bookmark : Icons.bookmark_border,
                  size: 17,
                  color: marked ? RiwaaColors.gold : null,
                ),
                label: Text(marked ? 'معلّمة' : 'علامة'),
              );
            },
          ),
        ],
      ),
    ],
  );
}

class _PageText extends StatefulWidget {
  const _PageText({
    required this.repository,
    required this.ayahs,
    required this.size,
    required this.marked,
    required this.onAyah,
  });
  final QuranRepository repository;
  final List<QuranAyah> ayahs;
  final double size;
  final int? marked;
  final void Function(QuranAyah) onAyah;
  @override
  State<_PageText> createState() => _PageTextState();
}

class _PageTextState extends State<_PageText> {
  final _target = GlobalKey();
  late final _taps = {
    for (final a in widget.ayahs)
      a.offset: TapGestureRecognizer()..onTap = () => widget.onAyah(a),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_target.currentContext case final target? when mounted) {
        Scrollable.ensureVisible(target, alignment: .3);
      }
    });
  }

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'Amiri Quran',
      fontSize: widget.size,
      height: 1.92,
      color: context.ink,
    );
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(
        Text.rich(
          TextSpan(children: spans),
          style: style,
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
        ),
      );
      spans = [];
    }

    for (final a in widget.ayahs) {
      if (a.number == 1) {
        flush();
        blocks.add(
          SectionTitle('سورة ${widget.repository.surahName(a.surah)}'),
        );
        if (a.opening case final opening?) {
          blocks.add(Text(opening, style: style, textAlign: TextAlign.center));
        }
      }
      final marked = a.offset == widget.marked;
      // صفحة المجاورة المعاد بناؤها لا تكرر المفتاح.
      if (marked) {
        spans.add(WidgetSpan(child: SizedBox.shrink(key: _target)));
      }
      spans.add(
        TextSpan(
          text: '${a.verse} \u06DD${arabicNumber(a.number)} ',
          recognizer: _taps[a.offset],
          style: marked
              ? TextStyle(backgroundColor: RiwaaColors.gold.withAlpha(70))
              : null,
        ),
      );
    }
    flush();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...blocks,
          const Muted(TanzilRepository.attribution, align: TextAlign.center),
        ],
      ),
    );
  }
}
