import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';

class TasbeehSession extends ChangeNotifier {
  static const phrases = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
    'لا حول ولا قوة إلا بالله',
  ];
  TasbeehSession([this._prefs])
    : _selected = (_prefs?.getInt('tasbeeh.selected') ?? 0).clamp(
        0,
        phrases.length - 1,
      ),
      _counts = List.generate(
        phrases.length,
        (i) => _prefs?.getInt('tasbeeh.count.$i') ?? 0,
      );
  final SharedPreferences? _prefs;
  final List<int> _counts;
  int _selected;
  void Function(int phrase)? onIncrement;
  int get selected => _selected;
  int get count => _counts[_selected];

  void select(int index) {
    if (index == _selected) return;
    RangeError.checkValidIndex(index, phrases);
    _selected = index;
    _prefs?.setInt('tasbeeh.selected', index);
    notifyListeners();
  }

  /// التالية (1) أو السابقة (-1) مع الدوران بين طرفي القائمة.
  void step(int by) => select((_selected + by) % phrases.length);

  void increment() {
    _counts[_selected]++;
    _prefs?.setInt('tasbeeh.count.$_selected', count);
    onIncrement?.call(_selected);
    notifyListeners();
  }

  void reset() {
    _counts[_selected] = 0;
    _prefs?.setInt('tasbeeh.count.$_selected', 0);
    notifyListeners();
  }
}

class TasbeehScreen extends StatefulWidget {
  const TasbeehScreen({super.key, required this.session});
  final TasbeehSession session;
  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen> {
  TasbeehSession get session => widget.session;
  double _dragged = 0;

  /// جهة دخول البطاقة: 1 من اليمين، -1 من اليسار، 0 بلا حركة.
  int _direction = 0;

  void _swipeEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final movement = velocity.abs() > 300 ? velocity : _dragged;
    if (movement.abs() < 50) return;
    // السحب لليسار = التالي.
    _direction = movement < 0 ? 1 : -1;
    session.step(_direction);
  }

  Future<void> _choose(BuildContext context) async {
    final selection = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (var i = 0; i < TasbeehSession.phrases.length; i++)
              ListTile(
                selected: i == session.selected,
                title: Text(TasbeehSession.phrases[i]),
                trailing: i == session.selected
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.of(context).pop(i),
              ),
          ],
        ),
      ),
    );
    if (selection != null && context.mounted) {
      _direction = 0;
      session.select(selection);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, child) => RiwaaPage(
      title: 'عدّاد التسبيح',
      caption: 'اختاري تسبيحة وابدئي العدّ',
      children: [
        RowPanel(
          icon: Icons.list,
          title: 'قائمة التسبيحات',
          subtitle: 'اختاري من القائمة',
          onTap: () => _choose(context),
          trailing: const Icon(Icons.expand_more, size: 20),
        ),
        const SizedBox(height: 9),
        GestureDetector(
          onHorizontalDragStart: (_) => _dragged = 0,
          onHorizontalDragUpdate: (details) =>
              _dragged += details.primaryDelta ?? 0,
          onHorizontalDragEnd: _swipeEnd,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(session.selected),
            tween: Tween(begin: _direction * 0.25, end: 0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) => FractionalTranslation(
              translation: Offset(offset, 0),
              child: child,
            ),
            child: Panel(
              color: context.tint,
              padding: EdgeInsets.zero,
              onTap: session.increment,
              child: CustomPaint(
                painter: GeometricLines(
                  context.isDark
                      ? RiwaaColors.sage.withAlpha(70)
                      : RiwaaColors.sage.withAlpha(66),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(19),
                  child: Column(
                    children: [
                      const Muted('التسبيحة الحالية'),
                      Text(
                        TasbeehSession.phrases[session.selected],
                        textAlign: TextAlign.center,
                        style: context.ui.textTheme.headlineSmall?.copyWith(
                          color: context.ink,
                        ),
                      ),
                      const SizedBox(height: 13),
                      CountRing(
                        value: arabicNumber(session.count),
                        label: 'مرة',
                        color: context.brand,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: session.increment,
          icon: const Icon(Icons.add),
          label: const Text('تسبيح'),
        ),
        const SizedBox(height: 7),
        OutlinedButton.icon(
          onPressed: session.count == 0 ? null : session.reset,
          icon: const Icon(Icons.restart_alt),
          label: const Text('تصفير العداد'),
        ),
        const SizedBox(height: 6),
        const Muted(
          'يُحفَظ العدّ على هذا الجهاز لكل تسبيحة.',
          align: TextAlign.center,
        ),
      ],
    ),
  );
}
