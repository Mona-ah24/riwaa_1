import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/seerah.dart';
import '../domain/seerah_repository.dart';

void _open(BuildContext context, Widget page) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => page));

class SeerahHomeScreen extends StatefulWidget {
  const SeerahHomeScreen({super.key, required this.repository});
  final SeerahRepository repository;

  @override
  State<SeerahHomeScreen> createState() => _SeerahHomeScreenState();
}

class _SeerahHomeScreenState extends State<SeerahHomeScreen> {
  late final Future<List<SeerahCategory>> _future = widget.repository.categories();
  String? _expanded;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('السيرة النبوية'),
      actions: [
        TextButton(
          onPressed: () => _open(
            context,
            SeerahSearchScreen(repository: widget.repository),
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
        final events = categories.fold<int>(0, (sum, c) => sum + c.events.length);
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
                  const Muted('من المولد إلى الوفاة', align: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(
                    '${arabicNumber(categories.length)} مراحل · '
                    '${arabicNumber(events)} حدثًا',
                    style: const TextStyle(
                      color: RiwaaColors.gold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                const Flexible(child: SectionTitle('المراحل والأحداث')),
                const Spacer(),
                TextButton(
                  onPressed: () => _open(
                    context,
                    SeerahLibraryScreen(repository: widget.repository),
                  ),
                  child: const Text('المصادر'),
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
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.index,
    required this.category,
    required this.expanded,
    required this.onToggle,
    required this.onOpen,
  });

  final int index;
  final SeerahCategory category;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => Panel(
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
                  expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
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
                          '${arabicNumber(category.events.length)} حدث',
                        ].join(' · '),
                      ),
                    ],
                  ),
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
                    onTap: () => _open(
                      context,
                      SeerahEventScreen(event: event),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.bookmark_border, size: 16),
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
                                  ].join(' · '),
                                ),
                              ],
                            ),
                          ),
                          if (event.draft)
                            const _DraftBadge(),
                        ],
                      ),
                    ),
                  ),
                if (category.events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Muted('لا توجد أحداث بعد. تُضاف من المصدر المعتمد.'),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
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
  });

  final SeerahCategory category;
  final SeerahRepository repository;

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
              icon: Icons.menu_book_outlined,
              title: event.title,
              subtitle: [
                if (event.dateLabel != null) event.dateLabel!,
                if (event.place != null) event.place!,
              ].join(' · '),
              onTap: () => _open(context, SeerahEventScreen(event: event)),
            ),
          ),
      ],
    ),
  );
}

class SeerahEventScreen extends StatelessWidget {
  const SeerahEventScreen({super.key, required this.event});
  final SeerahEvent event;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('السيرة النبوية')),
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
      ],
    ),
  );
}

class SeerahSearchScreen extends StatefulWidget {
  const SeerahSearchScreen({super.key, required this.repository});
  final SeerahRepository repository;

  @override
  State<SeerahSearchScreen> createState() => _SeerahSearchScreenState();
}

class _SeerahSearchScreenState extends State<SeerahSearchScreen> {
  SeerahResults results = const SeerahResults();
  String query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('البحث في السيرة')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 20),
      children: [
        SearchBox(
          label: 'ابحثي في أسماء المراحل والأحداث',
          onChanged: (value) async {
            query = value;
            final found = await widget.repository.search(value);
            if (!mounted) return;
            setState(() => results = found);
          },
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
            for (final event in results.events)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: RowPanel(
                  icon: Icons.menu_book_outlined,
                  title: event.title,
                  subtitle: event.dateLabel,
                  onTap: () => _open(context, SeerahEventScreen(event: event)),
                ),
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
