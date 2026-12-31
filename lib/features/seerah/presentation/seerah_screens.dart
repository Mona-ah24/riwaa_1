import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/seerah.dart';
import '../domain/seerah_repository.dart';
import 'seerah_progress.dart';

void _open(BuildContext context, Widget page) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => page));

class SeerahHomeScreen extends StatefulWidget {
  const SeerahHomeScreen({
    super.key,
    required this.repository,
    this.preferences,
  });
  final SeerahRepository repository;
  final SharedPreferences? preferences;

  @override
  State<SeerahHomeScreen> createState() => _SeerahHomeScreenState();
}

class _SeerahHomeScreenState extends State<SeerahHomeScreen> {
  late final Future<List<SeerahCategory>> _future = widget.repository
      .categories();
  late final SeerahProgress _progress = SeerahProgress(widget.preferences);
  String? _expanded;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _openEvent(SeerahEvent event) {
    _progress.touch(event.categoryId, event.id);
    _open(context, SeerahEventScreen(event: event, progress: _progress));
  }

  /// تقدير دقائق القراءة من طول النص (١٥٠ كلمة في الدقيقة).
  static int minutesOf(SeerahEvent event) {
    final words = event.body
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .length;
    return (words / 150).ceil().clamp(1, 90);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('السيرة النبوية'),
      actions: [
        TextButton(
          onPressed: () => _open(
            context,
            SeerahSearchScreen(
              repository: widget.repository,
              progress: _progress,
            ),
          ),
          child: const Text('بحث'),
        ),
      ],
    ),
    body: FutureBuilder<List<SeerahCategory>>(
      future: _future,
      builder: (context, snapshot) {
        final categories = snapshot.data;
        if (categories == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final allEvents = [
          for (final category in categories) ...category.events,
        ];
        final minutes = allEvents.fold<int>(0, (sum, e) => sum + minutesOf(e));
        return ListenableBuilder(
          listenable: _progress,
          builder: (context, _) {
            final doneStages = categories
                .where(
                  (c) =>
                      c.events.isNotEmpty &&
                      c.events.every((e) => _progress.isRead(e.id)),
                )
                .length;
            final continueEvent = _continueEvent(categories);
            return ListView(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
                  decoration: BoxDecoration(
                    color: RiwaaColors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.brightness_7_outlined,
                        color: RiwaaColors.gold.withValues(alpha: .9),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'السيرة النبوية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Muted(
                        'من المولد إلى الوفاة',
                        align: TextAlign.center,
                        color: Colors.white70,
                      ),
                      const SizedBox(height: 6),
                      Divider(
                        color: RiwaaColors.gold.withValues(alpha: .35),
                        height: 14,
                      ),
                      Text(
                        '${arabicNumber(categories.length)} مراحل · '
                        '${arabicNumber(allEvents.length)} حدثًا · '
                        '${arabicNumber(minutes)} دقيقة',
                        style: const TextStyle(
                          color: RiwaaColors.gold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const SectionTitle('المراحل والأحداث'),
                    Muted(
                      'أكملت ${arabicNumber(doneStages)} من '
                      '${arabicNumber(categories.length)}',
                      color: RiwaaColors.gold,
                    ),
                  ],
                ),
                for (var i = 0; i < categories.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _StageCard(
                      index: i + 1,
                      category: categories[i],
                      expanded: _expanded == categories[i].id,
                      progress: _progress,
                      onToggle: () => setState(
                        () => _expanded = _expanded == categories[i].id
                            ? null
                            : categories[i].id,
                      ),
                      onOpen: () => _open(
                        context,
                        SeerahCategoryScreen(
                          category: categories[i],
                          repository: widget.repository,
                          progress: _progress,
                        ),
                      ),
                      onOpenEvent: _openEvent,
                    ),
                  ),
                if (continueEvent != null) ...[
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    onPressed: () => _openEvent(continueEvent),
                    icon: const Icon(Icons.play_arrow, size: 18),
                    label: Text(
                      'متابعة: ${continueEvent.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
    ),
  );

  /// آخر حدث فُتح ولم يكتمل، وإلا أول حدث غير مقروء.
  SeerahEvent? _continueEvent(List<SeerahCategory> categories) {
    final all = [for (final category in categories) ...category.events];
    if (all.isEmpty) return null;
    final lastId = _progress.lastEventId;
    for (final event in all) {
      if (event.id == lastId && !_progress.isRead(event.id)) return event;
    }
    for (final event in all) {
      if (!_progress.isRead(event.id)) return event;
    }
    return null;
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.index,
    required this.category,
    required this.expanded,
    required this.progress,
    required this.onToggle,
    required this.onOpen,
    required this.onOpenEvent,
  });

  final int index;
  final SeerahCategory category;
  final bool expanded;
  final SeerahProgress progress;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final ValueChanged<SeerahEvent> onOpenEvent;

  String get _status {
    final total = category.events.length;
    if (total == 0) return 'لا أحداث';
    final read = progress.readCount(category.events.map((e) => e.id));
    if (read == 0) return 'لم يبدأ';
    if (read == total) return 'مكتملة';
    return 'قيد القراءة';
  }

  @override
  Widget build(BuildContext context) {
    final read = progress.readCount(category.events.map((e) => e.id));
    final total = category.events.length;
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: category.events.isEmpty ? onOpen : onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Row(
                children: [
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 18,
                    color: context.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Muted(
                          [
                            if (category.era != null) category.era!,
                            '${arabicNumber(total)} حدث',
                          ].join(' · '),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _status,
                        style: TextStyle(
                          fontSize: 11,
                          color: read == total && total > 0
                              ? context.brand
                              : RiwaaColors.gold,
                        ),
                      ),
                      if (total > 0)
                        Muted('${arabicNumber(read)}/${arabicNumber(total)}'),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: RiwaaColors.gold),
                    ),
                    child: Text(
                      arabicNumber(index),
                      style: const TextStyle(
                        color: RiwaaColors.gold,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Column(
                children: [
                  Divider(color: context.line, height: 1),
                  for (final event in category.events)
                    InkWell(
                      onTap: () => onOpenEvent(event),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => progress.toggleBookmark(event.id),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: Icon(
                                  progress.isBookmarked(event.id)
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  size: 16,
                                  color: progress.isBookmarked(event.id)
                                      ? RiwaaColors.gold
                                      : context.muted,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => progress.toggleRead(event.id),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: Icon(
                                  progress.isRead(event.id)
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  size: 16,
                                  color: progress.isRead(event.id)
                                      ? RiwaaColors.green
                                      : context.muted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    event.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Muted(
                                    [
                                      if (event.dateLabel != null)
                                        event.dateLabel!,
                                      if (event.place != null) event.place!,
                                      '${arabicNumber(_SeerahHomeScreenState.minutesOf(event))} دقائق',
                                    ].join(' · '),
                                  ),
                                ],
                              ),
                            ),
                            if (event.draft) const _DraftBadge(),
                          ],
                        ),
                      ),
                    ),
                  if (category.events.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Muted(
                        'لا توجد أحداث بعد. تُضاف من المصدر المعتمد.',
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

class _DraftBadge extends StatelessWidget {
  const _DraftBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: RiwaaColors.gold.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Text(
      'نص مؤقت',
      style: TextStyle(fontSize: 10, color: RiwaaColors.gold),
    ),
  );
}

class SeerahCategoryScreen extends StatelessWidget {
  const SeerahCategoryScreen({
    super.key,
    required this.category,
    required this.repository,
    this.progress,
  });

  final SeerahCategory category;
  final SeerahRepository repository;
  final SeerahProgress? progress;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(category.title)),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
      children: [
        if (category.summary != null) ...[
          Muted(category.summary!),
          const SizedBox(height: 10),
        ],
        if (category.events.isEmpty)
          const EmptyPanel(
            icon: Icons.menu_book_outlined,
            title: 'لا توجد أحداث بعد',
            detail: 'تُضاف أحداث هذه المرحلة من المصدر المعتمد.',
          ),
        for (final event in category.events)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: RowPanel(
              icon: (progress?.isRead(event.id) ?? false)
                  ? Icons.check_circle
                  : Icons.menu_book_outlined,
              title: event.title,
              subtitle: [
                if (event.dateLabel != null) event.dateLabel!,
                if (event.place != null) event.place!,
              ].join(' · '),
              onTap: () => _open(
                context,
                SeerahEventScreen(event: event, progress: progress),
              ),
            ),
          ),
      ],
    ),
  );
}

class SeerahEventScreen extends StatelessWidget {
  const SeerahEventScreen({super.key, required this.event, this.progress});
  final SeerahEvent event;
  final SeerahProgress? progress;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: progress ?? _NoProgress.instance,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('السيرة النبوية'),
      actions: [
        if (progress != null)
          IconButton(
            tooltip: 'حفظ الحدث',
            onPressed: () => progress!.toggleBookmark(event.id),
            icon: Icon(
              progress!.isBookmarked(event.id)
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: progress!.isBookmarked(event.id)
                  ? RiwaaColors.gold
                  : null,
            ),
          ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
      children: [
        Panel(
          border: RiwaaColors.gold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (event.draft) const _DraftBadge(),
                  const Spacer(),
                  if (event.dateLabel != null)
                    Flexible(
                      child: Muted(
                        event.dateLabel!,
                        color: RiwaaColors.gold,
                        align: TextAlign.end,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
              if (event.place != null) Muted(event.place!),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Panel(
          child: Text(
            event.body,
            style: const TextStyle(fontSize: 15, height: 1.95),
          ),
        ),
        if (event.lessons.isNotEmpty) ...[
          const SizedBox(height: 10),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('الدروس والعبر'),
                for (final lesson in event.lessons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('◆  ', style: TextStyle(fontSize: 10)),
                        Expanded(
                          child: Text(
                            lesson,
                            style: const TextStyle(height: 1.8),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('المصادر'),
              for (var i = 0; i < event.sources.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${arabicNumber(i + 1)}. ${event.sources[i].title}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (event.sources[i].author != null)
                        Muted(event.sources[i].author!),
                      if (event.sources[i].detail != null)
                        Muted(event.sources[i].detail!),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => progress!.toggleRead(event.id),
            icon: Icon(
              progress!.isRead(event.id)
                  ? Icons.check_circle
                  : Icons.check_circle_outline,
              size: 18,
            ),
            label: Text(
              progress!.isRead(event.id) ? 'مقروء · إلغاء' : 'علّمي كمقروء',
            ),
          ),
        ],
      ],
    ),
  );
}

class SeerahSearchScreen extends StatefulWidget {
  const SeerahSearchScreen({
    super.key,
    required this.repository,
    this.progress,
  });
  final SeerahRepository repository;
  final SeerahProgress? progress;

  @override
  State<SeerahSearchScreen> createState() => _SeerahSearchScreenState();
}

class _SeerahSearchScreenState extends State<SeerahSearchScreen> {
  static const suggestions = [
    'الهجرة',
    'بدر',
    'الخندق',
    'الفتح',
    'الوفاة',
    'الأمانة',
  ];

  SeerahResults results = const SeerahResults();
  String query = '';
  final _controller = TextEditingController();
  late final Future<Map<String, String>> _titles = widget.repository
      .categories()
      .then((list) => {for (final c in list) c.id: c.title});

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run(String value) async {
    query = value;
    final found = await widget.repository.search(value);
    if (!mounted) return;
    setState(() => results = found);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('البحث في السيرة')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
      children: [
        SearchBox(
          label: 'ابحثي في أسماء المراحل والأحداث',
          controller: _controller,
          onChanged: _run,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final word in suggestions)
                ActionChip(
                  label: Text(word, style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    _controller.text = word;
                    _run(word);
                  },
                ),
            ],
          ),
        ),
        if (query.trim().isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Muted('البحث في العناوين فقط، لا داخل النصوص الكاملة.'),
          )
        else if (results.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: EmptyPanel(
              icon: Icons.search_off,
              title: 'لا نتائج',
              detail: 'جرّبي كلمة أخرى من أسماء المراحل أو الأحداث.',
            ),
          )
        else ...[
          if (results.categories.isNotEmpty) ...[
            SectionTitle('مراحل · ${arabicNumber(results.categories.length)}'),
            for (final category in results.categories)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: RowPanel(
                  icon: Icons.layers_outlined,
                  title: category.title,
                  subtitle: category.era,
                  onTap: () => _open(
                    context,
                    SeerahCategoryScreen(
                      category: category,
                      repository: widget.repository,
                    ),
                  ),
                ),
              ),
          ],
          if (results.events.isNotEmpty) ...[
            SectionTitle('أحداث · ${arabicNumber(results.events.length)}'),
            FutureBuilder<Map<String, String>>(
              future: _titles,
              builder: (context, snapshot) {
                final titles = snapshot.data ?? const <String, String>{};
                final grouped = <String, List<SeerahEvent>>{};
                for (final event in results.events) {
                  grouped.putIfAbsent(event.categoryId, () => []).add(event);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final entry in grouped.entries) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 4),
                        child: Muted(
                          titles[entry.key] ?? entry.key,
                          color: RiwaaColors.gold,
                        ),
                      ),
                      for (final event in entry.value)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: RowPanel(
                            icon: (widget.progress?.isRead(event.id) ?? false)
                                ? Icons.check_circle
                                : Icons.menu_book_outlined,
                            title: event.title,
                            subtitle: event.dateLabel,
                            onTap: () => _open(
                              context,
                              SeerahEventScreen(
                                event: event,
                                progress: widget.progress,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ],
        ],
      ],
    ),
  );
}

class SeerahLibraryScreen extends StatefulWidget {
  const SeerahLibraryScreen({super.key, required this.repository});
  final SeerahRepository repository;

  @override
  State<SeerahLibraryScreen> createState() => _SeerahLibraryScreenState();
}

class _SeerahLibraryScreenState extends State<SeerahLibraryScreen> {
  late final Future<List<SeerahReferenceCategory>> _future = widget.repository
      .library();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المصادر')),
    body: FutureBuilder<List<SeerahReferenceCategory>>(
      future: _future,
      builder: (context, snapshot) {
        final categories = snapshot.data;
        if (categories == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
          children: [
            const Muted(
              'المصدر الأساسي المعتمد في هذا الإصدار، ومصادر مساندة. '
              'الروابط الخارجية تحتاج اتصالًا.',
            ),
            for (final category in categories) ...[
              SectionTitle(category.title),
              for (final book in category.books)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: RowPanel(
                    icon: Icons.menu_book_outlined,
                    title: book.title,
                    subtitle: book.author,
                    onTap: () => _open(
                      context,
                      SeerahBookScreen(book: book),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}

class SeerahBookScreen extends StatelessWidget {
  const SeerahBookScreen({super.key, required this.book});
  final SeerahBook book;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المرجع')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (book.author != null) Muted(book.author!),
              if (book.note != null) ...[
                const SizedBox(height: 8),
                Text(book.note!, style: const TextStyle(height: 1.9)),
              ],
            ],
          ),
        ),
        if (book.url != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: FilledButton(
              onPressed: () async {
                final ok = await launchUrl(Uri.parse(book.url!));
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تعذّر فتح الرابط')),
                  );
                }
              },
              child: const Text('فتح الرابط الخارجي'),
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Muted('لا يوجد رابط خارجي لهذا المرجع بعد.'),
          ),
      ],
    ),
  );
}

class _NoProgress {
  static final ChangeNotifier instance = ChangeNotifier();
}
