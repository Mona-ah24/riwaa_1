import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/text_search.dart';
import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/azkar_repository.dart';
import 'azkar_state.dart';

IconData _iconFor(String title) {
  const rules = <(String, IconData)>[
    ('الصباح', Icons.light_mode_outlined),
    ('المساء', Icons.dark_mode_outlined),
    ('النوم', Icons.bedtime_outlined),
    ('الاستيقاظ', Icons.wb_twilight_outlined),
    ('السلام من الصلاة', Icons.mosque_outlined),
    ('المسجد', Icons.mosque_outlined),
    ('الأذان', Icons.campaign_outlined),
    ('الوضوء', Icons.water_drop_outlined),
    ('الخلاء', Icons.soap_outlined),
    ('الطعام', Icons.restaurant_outlined),
    ('الإفطار', Icons.nightlight_outlined),
    ('السفر', Icons.luggage_outlined),
    ('المرض', Icons.healing_outlined),
    ('الهم', Icons.volunteer_activism_outlined),
    ('الكرب', Icons.volunteer_activism_outlined),
    ('الحزن', Icons.volunteer_activism_outlined),
    ('المطر', Icons.water_outlined),
    ('الريح', Icons.air_outlined),
    ('الرعد', Icons.thunderstorm_outlined),
    ('الاستخارة', Icons.help_outline),
    ('الدين', Icons.payments_outlined),
    ('الزواج', Icons.favorite_border),
    ('العلم', Icons.school_outlined),
    ('اللباس', Icons.checkroom_outlined),
    ('البيت', Icons.home_outlined),
    ('القبر', Icons.landscape_outlined),
  ];
  for (final rule in rules) {
    if (title.contains(rule.$1)) return rule.$2;
  }
  return Icons.auto_awesome_outlined;
}

/// الأبواب المميّزة تُعرض بلمسة ذهبية.
bool _isBronze(String title) =>
    title.contains('الصباح') ||
    title.contains('المساء') ||
    title.contains('بعد السلام');

String _uri(String category, [String? item]) => Uri(
  path: '/adhkar/counter',
  queryParameters: {'category': category, 'item': ?item},
).toString();

class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key, required this.repository, required this.state});
  final AzkarRepository repository;
  final AzkarState state;
  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> {
  int tab = 0;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final needle = searchKey(query);
    final all = widget.repository.categories();
    final visible = all.where((c) => tab == 0 ? !c.isDua : c.isDua);
    final filtered = visible
        .where((c) => searchKey(c.title).contains(needle))
        .toList();
    final results = [
      for (final cat in visible)
        for (final item in widget.repository.items(categoryId: cat.id))
          if (needle.isNotEmpty && searchKey(item.text).contains(needle))
            (cat, item),
    ];
    return RiwaaPage(
      title: 'الأذكار والأدعية',
      caption: 'تصفّح التصنيفات أو ابحث في النص',
      children: [
        SearchBox(
          label: 'ابحث في التصنيف أو النص',
          onChanged: (x) => setState(() => query = x),
        ),
        const SizedBox(height: 8),
        ChoiceStrip(
          labels: const ['الأذكار', 'الأدعية'],
          index: tab,
          onChanged: (i) => setState(() => tab = i),
        ),
        ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const SectionTitle('التصنيفات'),
                  Muted(
                    '${arabicNumber(filtered.length)} بابًا · '
                    '${arabicNumber(filtered.fold<int>(0, (sum, c) => sum + c.count))} ذكرًا',
                  ),
                ],
              ),
              TileGrid(
                tiles: [
                  for (final cat in filtered)
                    _CategoryTile(
                      title: cat.title,
                      icon: _iconFor(cat.title),
                      total: cat.count,
                      done: widget.state.doneIn(cat.id).length,
                      bronze: _isBronze(cat.title),
                      onTap: () => context.push(_uri(cat.id)),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (needle.isNotEmpty) ...[
          const SectionTitle('نتائج في النصوص'),
          if (results.isEmpty) const Muted('لا توجد نتائج مطابقة.'),
          for (final res in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Panel(
                onTap: () => context.push(_uri(res.$1.id, res.$2.id)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      res.$1.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      res.$2.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SectionTitle('مساحتك الشخصية'),
        RowPanel(
          icon: Icons.favorite_border,
          title: 'المفضلة',
          onTap: () => context.push(_uri('favorites')),
        ),
        const SizedBox(height: 8),
        RowPanel(
          icon: Icons.add,
          title: 'أذكاري الشخصية',
          subtitle: 'نصوصك الخاصة منفصلة عن محتوى المصادر',
          bronze: true,
          onTap: () => context.push('/adhkar/personal'),
        ),
        const SizedBox(height: 8),
        const Muted('المصادر: Seen Arabic وOpenDua، بالرجوع إلى حصن المسلم.'),
      ],
    );
  }
}

/// بطاقة تصنيف: شارة المنجز من الكل وشريط تقدم، كما في التصميم.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.icon,
    required this.total,
    required this.done,
    required this.bronze,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final int total;
  final int done;
  final bool bronze;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (done / total).clamp(0, 1).toDouble();
    return Panel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: ratio >= 1 ? RiwaaColors.green : context.tint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${arabicNumber(done)}/${arabicNumber(total)}',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ratio >= 1 ? Colors.white : context.brand,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconChip(icon, bronze: bronze),
            ],
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 4,
              backgroundColor: context.line,
              color: RiwaaColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class DhikrCounterScreen extends StatefulWidget {
  const DhikrCounterScreen({
    super.key,
    required this.repository,
    required this.state,
    required this.categoryId,
    this.itemId,
  });
  final AzkarRepository repository;
  final AzkarState state;
  final String categoryId;
  final String? itemId;

  /// مهلة قصيرة تظهر فيها علامة الاكتمال قبل الانتقال.
  static const advanceDelay = Duration(milliseconds: 600);
  @override
  State<DhikrCounterScreen> createState() => _DhikrCounterScreenState();
}

class _DhikrCounterScreenState extends State<DhikrCounterScreen> {
  int? index;
  bool auto = true;
  Timer? _advance;
  double _dragged = 0;

  /// 1 للتالي (يدخل من اليسار كقلب صفحة المصحف)، -1 للسابق.
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _open();
  }

  List<Dhikr> _items() {
    // بلا مرجع: النصوص الشخصية لا تُعرض على أنها مأثورة.
    final personal = [
      for (final x in widget.state.personal)
        Dhikr(id: x.id, text: x.text, target: x.repeatCount),
    ];
    return switch (widget.categoryId) {
      'favorites' => {
        for (final cat in widget.repository.categories())
          for (final x in widget.repository.items(categoryId: cat.id))
            if (widget.state.saved(x.id)) x.id: x,
        for (final x in personal)
          if (widget.state.saved(x.id)) x.id: x,
      }.values.toList(),
      'personal' => personal,
      _ => widget.repository.items(categoryId: widget.categoryId),
    };
  }

  /// عند الفتح فقط: التصنيف المكتمل يبدأ من جديد، وغيره يعود لموضعه.
  void _open() {
    final items = _items();
    final counted = items.where((x) => x.target != null).toList();
    final allDone =
        counted.isNotEmpty &&
        counted.every((x) => widget.state.isDone(widget.categoryId, x.id));
    if (allDone) {
      widget.state.restart(widget.categoryId, counted.map((x) => x.id));
      widget.state.clearDone(widget.categoryId);
      index = 0;
      return;
    }
    widget.state.normalizeCounts(widget.categoryId, {
      for (final x in counted) x.id: x.target!,
    });
    final wanted = widget.itemId ?? widget.state.lastItem(widget.categoryId);
    final found = items.indexWhere((x) => x.id == wanted);
    index = found < 0 ? 0 : found;
    if (items.isNotEmpty) {
      widget.state.remember(widget.categoryId, items[index!].id);
    }
  }

  void _goTo(int value) {
    _advance?.cancel();
    final items = _items();
    if (value >= 0 && value < items.length) {
      widget.state.remember(widget.categoryId, items[value].id);
    }
    _direction = value > (index ?? 0) ? 1 : -1;
    setState(() => index = value);
  }

  /// مثل قلب صفحات المصحف: السحب لليمين = التالي (يدخل من اليسار)،
  /// والسحب لليسار = السابق (يدخل من اليمين)، دون دوران.
  void _swipeEnd(DragEndDetails details, int active, int length) {
    final velocity = details.primaryVelocity ?? 0;
    final movement = velocity.abs() > 300 ? velocity : _dragged;
    if (movement.abs() < 50) return;
    final next = movement > 0 ? active + 1 : active - 1;
    if (next >= 0 && next < length) _goTo(next);
  }

  void _count(String key, int target, int active, int length) {
    final completed = widget.state.increment(key, target);
    if (!completed) return;
    // يُسجَّل فورًا حتى لا يضيع إن غادرت قبل انقضاء المهلة.
    widget.state.markDone(
      widget.categoryId,
      key.substring(widget.categoryId.length + 1),
    );
    // إكمال آخر ذكر ينهي الجولة: الدخول التالي من البداية.
    if (active == length - 1) {
      widget.state.remember(widget.categoryId, _items().first.id);
    }
    // التهنئة مرة واحدة عند إتمام التصنيف كله، لا بعد كل ذكر.
    final counted = [
      for (final x in _items())
        if (x.target != null) x,
    ];
    final categoryDone =
        counted.isNotEmpty &&
        counted.every((x) => widget.state.isDone(widget.categoryId, x.id));
    if (categoryDone) _announceDone();
    _advance?.cancel();
    final moveNext = auto && active + 1 < length;
    _advance = Timer(DhikrCounterScreen.advanceDelay, () {
      if (!mounted) return;
      widget.state.resetCount(key);
      if (moveNext) _goTo(active + 1);
    });
  }

  /// لافتة أسفل الشاشة عند إتمام التصنيف كله.
  bool done = false;

  void _announceDone() {
    if (done || !mounted) return;
    setState(() => done = true);
  }

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DhikrCounterScreen old) {
    super.didUpdateWidget(old);
    if (widget.categoryId != old.categoryId || widget.itemId != old.itemId) {
      _advance?.cancel();
      _open();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) {
      final favoriteList = widget.categoryId == 'favorites';
      final personalList = widget.categoryId == 'personal';
      final notes = {
        for (final x in widget.state.personal) x.id: x.description,
      };
      final category = widget.repository
          .categories()
          .where((x) => x.id == widget.categoryId)
          .firstOrNull;
      final items = _items();
      final active = items.isEmpty
          ? 0
          : (index ?? 0).clamp(0, items.length - 1);
      final item = items.isEmpty ? null : items[active];
      final target = item?.target;
      // العدّ محفوظ لكل تصنيف، لأن الصباح والمساء يشتركان في معرّفات.
      final key = '${widget.categoryId}/${item?.id}';
      final count = target == null
          ? 0
          : widget.state.count(key).clamp(0, target);
      // الإكمال يبقى ظاهرًا حتى بعد تصفير العدّ التلقائي، فيعتمد على
      // الحالة المحفوظة لا على العدّ وحده.
      final atTarget =
          target != null &&
          (count >= target ||
              (item != null && widget.state.isDone(widget.categoryId, item.id)));
      final increment = target == null || atTarget
          ? null
          : () => _count(key, target, active, items.length);
      return RiwaaPage(
        title: favoriteList
            ? 'المفضلة'
            : personalList
            ? 'أذكاري الشخصية'
            : category?.title ?? 'عداد الذكر',
        caption: item == null
            ? null
            : 'الذكر ${arabicNumber(active + 1)} من ${arabicNumber(items.length)}',
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text(
                      'تقدمك',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Muted(
                      item == null
                          ? 'لا توجد نصوص هنا'
                          : '${arabicNumber(active + 1)} من ${arabicNumber(items.length)}',
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                    value: item == null ? 0 : (active + 1) / items.length,
                    minHeight: 5,
                    backgroundColor: context.tint,
                    color: context.brand,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          if (item == null)
            EmptyPanel(
              icon: Icons.article_outlined,
              title: favoriteList
                  ? 'لا توجد عناصر مفضّلة'
                  : personalList
                  ? 'لا توجد أذكار شخصية'
                  : 'نص الذكر غير متوفر',
              detail: favoriteList
                  ? 'أضف نصًا من أحد التصنيفات.'
                  : personalList
                  ? 'أضف ذكرًا من صفحة أذكاري الشخصية.'
                  : 'تعذّر تحميل نصوص هذا التصنيف.',
            )
          else ...[
            GestureDetector(
              onHorizontalDragStart: (_) => _dragged = 0,
              onHorizontalDragUpdate: (details) =>
                  _dragged += details.primaryDelta ?? 0,
              onHorizontalDragEnd: (details) =>
                  _swipeEnd(details, active, items.length),
              // إحداثيات مطلقة (لا Directional) حتى لا تنقلب مع اتجاه النص.
              child: AnimatedSwitcher(
                key: ValueKey(widget.categoryId),
                duration: const Duration(milliseconds: 220),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  fit: StackFit.passthrough,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, animation) {
                  final incoming = child.key == ValueKey(item.id);
                  return IgnorePointer(
                    ignoring: !incoming,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(
                          (incoming ? -_direction : _direction).toDouble(),
                          0,
                        ),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(item.id),
                  child: Panel(
                    onTap: increment,
                    child: Column(
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: IconButton(
                            tooltip: widget.state.saved(item.id)
                                ? 'إزالة من المفضلة'
                                : 'إضافة للمفضلة',
                            icon: Icon(
                              widget.state.saved(item.id)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                            onPressed: () {
                              _advance?.cancel();
                              widget.state.favorite(item.id);
                            },
                          ),
                        ),
                        Text(
                          item.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 23, height: 1.9),
                        ),
                        if (item.reference != null)
                          Muted(item.reference!, align: TextAlign.center),
                        if (notes[item.id]?.isNotEmpty ?? false)
                          Muted(notes[item.id]!, align: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (target != null) ...[
              const SizedBox(height: 12),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 164,
                    height: 164,
                    child: CircularProgressIndicator(
                      value: (count / target).clamp(0, 1),
                      strokeWidth: 3.5,
                      backgroundColor: RiwaaColors.gold.withValues(alpha: .25),
                      color: RiwaaColors.gold,
                    ),
                  ),
                  CountRing(
                    value: arabicNumber(count),
                    label:
                        'من ${arabicNumber(target)}\nاضغط للعد',
                    color: context.brand,
                    onTap: increment,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: Icon(atTarget ? Icons.check : Icons.add),
                label: Text(atTarget ? 'اكتمل' : 'احسب تكرارًا'),
                onPressed: increment,
              ),
            ],
            if (target != null) ...[
              const SizedBox(height: 8),
              Center(
                child: OutlinedButton(
                  onPressed: count > 0 || atTarget
                      ? () {
                          _advance?.cancel();
                          widget.state.resetCount(key);
                          widget.state.unmarkDone(
                            widget.categoryId,
                            item.id,
                          );
                          if (done) setState(() => done = false);
                        }
                      : null,
                  child: const Text('تصفير العداد'),
                ),
              ),
            ],
            if (done)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Material(
                  color: RiwaaColors.green,
                  borderRadius: BorderRadius.circular(14),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'أحسنت وبارك الله فيك',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (target != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  notes.containsKey(item.id)
                      ? 'انتقال تلقائي عند إكمال العدد'
                      : 'انتقال تلقائي عند إكمال العدد المنقول',
                ),
                value: auto,
                onChanged: (x) {
                  _advance?.cancel();
                  setState(() => auto = x);
                },
              ),
          ],
        ],
      );
    },
  );
}
