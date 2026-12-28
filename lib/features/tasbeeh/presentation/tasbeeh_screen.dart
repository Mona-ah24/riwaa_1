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
  int get selected => _selected;
  int get count => _counts[_selected];

  void select(int index) {
    if (index == _selected) return;
    RangeError.checkValidIndex(index, phrases);
    _selected = index;
    _prefs?.setInt('tasbeeh.selected', index);
    notifyListeners();
  }

  void increment() {
    _counts[_selected]++;
    _prefs?.setInt('tasbeeh.count.$_selected', count);
    notifyListeners();
  }

  void reset() {
    _counts[_selected] = 0;
    _prefs?.setInt('tasbeeh.count.$_selected', 0);
    notifyListeners();
  }
}

class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key, required this.session});
  final TasbeehSession session;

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
    if (selection != null && context.mounted) session.select(selection);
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
        Panel(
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
