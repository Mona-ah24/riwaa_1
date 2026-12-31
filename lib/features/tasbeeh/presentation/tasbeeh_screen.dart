import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart' as chime_audio;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';

/// نغمة قصيرة عند إتمام التسبيحة.
///
/// لا تستخدم just_audio إطلاقًا: التطبيق يفعّل just_audio_background وهو
/// يسمح بمشغّل واحد فقط، ومشغّل الصوتيات يحجزه. هنا محرّك مستقل
/// (audioplayers) يشتغل بجانب التلاوة دون تعارض.
class TasbeehChime {
  TasbeehChime({this.asset = 'audio/tasbeeh_chime.mp3'});

  /// مسار نسبي داخل assets/ كما يتوقعه audioplayers.
  final String asset;

  /// تُعطَّل في الاختبارات.
  static bool enabled = true;

  chime_audio.AudioPlayer? _player;
  bool _busy = false;

  Future<chime_audio.AudioPlayer> _ensure() async {
    final existing = _player;
    if (existing != null) return existing;
    final player = chime_audio.AudioPlayer();
    // النغمة تُخلط مع التلاوة ولا توقفها.
    try {
      await player.setAudioContext(
        chime_audio.AudioContextConfig(
          focus: chime_audio.AudioContextConfigFocus.mixWithOthers,
          respectSilence: false,
          stayAwake: false,
        ).build(),
      );
    } catch (error) {
      debugPrint('Riwaa chime audio context: $error');
    }
    _player = player;
    return player;
  }

  Future<void> play() async {
    if (!enabled || _busy) return;
    _busy = true;
    try {
      final player = await _ensure();
      await player.stop();
      await player.play(chime_audio.AssetSource(asset));
      debugPrint('Riwaa chime: playing $asset');
    } catch (error) {
      debugPrint('Riwaa chime could not play $asset: $error');
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (fallbackError) {
        debugPrint('Riwaa chime system sound failed: $fallbackError');
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> dispose() async {
    final player = _player;
    _player = null;
    if (player == null) return;
    try {
      await player.dispose();
    } catch (error) {
      debugPrint('Riwaa chime dispose error: $error');
    }
  }
}

/// تسبيحة واحدة في القائمة: نص وهدف، ومخصّصة أو من الأصل.
class TasbeehPhrase {
  const TasbeehPhrase({
    required this.id,
    required this.text,
    required this.target,
    this.custom = false,
  });
  final String id, text;
  final int target;
  final bool custom;
}

class TasbeehSession extends ChangeNotifier {
  static const phrases = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
    'لا حول ولا قوة إلا بالله',
  ];

  /// الهدف المعتاد لكل تسبيحة، كما في التصميم.
  static const targets = [33, 33, 34, 100, 100, 100];

  TasbeehSession([this._prefs])
    : _selected = (_prefs?.getInt('tasbeeh.selected') ?? 0).clamp(
        0,
        phrases.length - 1,
      ),
      _counts = List.generate(
        phrases.length,
        (i) => _prefs?.getInt('tasbeeh.count.$i') ?? 0,
      ),
      _autoSave = _prefs?.getBool('tasbeeh.autosave') ?? true;
  final SharedPreferences? _prefs;
  final List<int> _counts;
  final List<TasbeehPhrase> _custom = [];
  int _selected;
  bool _autoSave;
  void Function(int phrase)? onIncrement;

  /// يُنادى مرة واحدة عند بلوغ كل تسبيحة هدفها.
  void Function(int phrase)? onTargetReached;
  final Set<int> _announced = {};

  /// كل التسبيحات: الأصلية ثم المخصّصة.
  List<TasbeehPhrase> get items => [
    for (var i = 0; i < phrases.length; i++)
      TasbeehPhrase(
        id: 'builtin-$i',
        text: phrases[i],
        target: targets[i],
      ),
    ..._custom,
  ];

  int get selected => _selected;
  int get count => _counts[_selected];
  int get target => items[_selected].target;
  bool get autoSave => _autoSave;

  int countFor(int index) => _counts[index];
  int get total => _counts.fold(0, (sum, value) => sum + value);

  /// تحميل التسبيحات المخصّصة المحفوظة على الجهاز.
  void loadCustom() {
    final raw = _prefs?.getStringList('tasbeeh.custom') ?? const <String>[];
    _custom
      ..clear()
      ..addAll([
        for (final line in raw)
          if (line.split('|') case [final id, final text, final target])
            if (int.tryParse(target) != null)
              TasbeehPhrase(
                id: id,
                text: text,
                target: int.parse(target),
                custom: true,
              ),
      ]);
    _grow();
    notifyListeners();
  }

  void _grow() {
    final need = items.length;
    while (_counts.length < need) {
      final index = _counts.length;
      _counts.add(_prefs?.getInt('tasbeeh.count.$index') ?? 0);
    }
  }

  Future<void> addCustom(String text, int target) async {
    final id = 'custom-${DateTime.now().microsecondsSinceEpoch}';
    _custom.add(
      TasbeehPhrase(id: id, text: text.trim(), target: target, custom: true),
    );
    _grow();
    await _saveCustom();
    _selected = items.length - 1;
    if (_autoSave) _prefs?.setInt('tasbeeh.selected', _selected);
    notifyListeners();
  }

  Future<void> removeCustom(int index) async {
    if (index < phrases.length || index >= items.length) return;
    _custom.removeAt(index - phrases.length);
    _grow();
    await _saveCustom();
    if (_selected >= items.length) _selected = items.length - 1;
    notifyListeners();
  }

  Future<void> _saveCustom() async {
    await _prefs?.setStringList('tasbeeh.custom', [
      for (final item in _custom) '${item.id}|${item.text}|${item.target}',
    ]);
  }

  /// مجموع اليوم: يُصفَّر تلقائيًا مع بداية يوم جديد.
  int get dailyTotal =>
      _prefs?.getInt('tasbeeh.day.${_dayKey(DateTime.now())}') ?? 0;

  static String _dayKey(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  void setAutoSave(bool value) {
    _autoSave = value;
    _prefs?.setBool('tasbeeh.autosave', value);
    notifyListeners();
  }

  void select(int index) {
    if (index == _selected) return;
    RangeError.checkValidIndex(index, items);
    _selected = index;
    if (_autoSave) _prefs?.setInt('tasbeeh.selected', index);
    notifyListeners();
  }

  /// التالية (1) أو السابقة (-1) مع الدوران بين طرفي القائمة.
  void step(int by) => select((_selected + by) % items.length);

  void increment() {
    _counts[_selected]++;
    final prefs = _prefs;
    if (_autoSave && prefs != null) {
      prefs.setInt('tasbeeh.count.$_selected', count);
      final key = 'tasbeeh.day.${_dayKey(DateTime.now())}';
      prefs.setInt(key, (prefs.getInt(key) ?? 0) + 1);
    }
    onIncrement?.call(_selected);
    if (_counts[_selected] == items[_selected].target &&
        _announced.add(_selected)) {
      onTargetReached?.call(_selected);
    }
    notifyListeners();
  }

  void reset() {
    _announced.remove(_selected);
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
  final _chime = TasbeehChime();
  double _dragged = 0;

  @override
  void initState() {
    super.initState();
    widget.session.onTargetReached = (_) => unawaited(_chime.play());
    widget.session.loadCustom();
  }

  Future<void> _addCustom(BuildContext context) async {
    final text = TextEditingController();
    final target = TextEditingController(text: '33');
    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('أضف تسبيحًا'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: text,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'نص التسبيح'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الهدف'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    final number = int.tryParse(target.text.trim()) ?? 33;
    if (added == true && text.text.trim().isNotEmpty) {
      await widget.session.addCustom(
        text.text,
        number.clamp(1, 10000),
      );
    }
    text.dispose();
    target.dispose();
  }

  @override
  void dispose() {
    widget.session.onTargetReached = null;
    unawaited(_chime.dispose());
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, child) => RiwaaPage(
      title: 'السبحة',
      caption: 'التسابيح المحفوظة',
      children: [
        GestureDetector(
          onHorizontalDragStart: (_) => _dragged = 0,
          onHorizontalDragUpdate: (details) =>
              _dragged += details.primaryDelta ?? 0,
          onHorizontalDragEnd: _swipeEnd,
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
            key: ValueKey(session.selected),
            tween: Tween(begin: _direction * 0.25, end: 0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) => FractionalTranslation(
              translation: Offset(offset, 0),
              child: child,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: RiwaaColors.gold.withAlpha(140),
                      width: 2,
                    ),
                  ),
                  child: CountRing(
                    value: arabicNumber(session.count),
                    label: 'من ${arabicNumber(session.target)}',
                    color: Colors.white,
                    background: RiwaaColors.green,
                    borderColor: RiwaaColors.green,
                    caption: 'اضغط في الدائرة للتسبيح',
                    onTap: session.increment,
                  ),
                ),
              ),
            ),
          ),
              const SizedBox(height: 8),
              const Muted('التسبيحة الحالية', align: TextAlign.center),
              Text(
                session.items[session.selected].text,
                key: const ValueKey('tasbeeh-current'),
                textAlign: TextAlign.center,
                style: context.ui.textTheme.headlineSmall?.copyWith(
                  color: context.brand,
                ),
              ),
              const SizedBox(height: 4),
              const Muted('اسحب للتنقل بين التسابيح', align: TextAlign.center),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Panel(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
          child: Column(
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  const SectionTitle('التسابيح'),
                  TextButton.icon(
                    onPressed: () => _addCustom(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('أضف تسبيحًا'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                  InkWell(
                    onTap: () => session.setAutoSave(!session.autoSave),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            session.autoSave
                                ? Icons.check
                                : Icons.check_box_outline_blank,
                            size: 15,
                            color: session.autoSave
                                ? RiwaaColors.green
                                : context.muted,
                          ),
                          const SizedBox(width: 4),
                          Muted('حفظ تلقائي'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              for (var i = 0; i < session.items.length; i++)
                _PhraseRow(
                  phrase: session.items[i].text,
                  count: session.countFor(i),
                  active: i == session.selected,
                  custom: session.items[i].custom,
                  onTap: () {
                    _direction = 0;
                    session.select(i);
                  },
                  onDelete: session.items[i].custom
                      ? () => session.removeCustom(i)
                      : null,
                ),
              const Divider(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Muted(
                    'مجموع اليوم ${arabicNumber(session.dailyTotal)} تسبيحة',
                  ),
                  OutlinedButton.icon(
                    onPressed: session.count == 0 ? null : session.reset,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('تصفير العدّاد'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PhraseRow extends StatelessWidget {
  const _PhraseRow({
    required this.phrase,
    required this.count,
    required this.active,
    required this.onTap,
    this.custom = false,
    this.onDelete,
  });

  final String phrase;
  final int count;
  final bool active;
  final bool custom;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: active ? context.tint : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 34),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: active ? RiwaaColors.green : context.tint,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              arabicNumber(count),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : context.muted,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              phrase,
              style: context.ui.textTheme.titleMedium?.copyWith(
                fontSize: 17,
                color: active ? context.ink : context.muted,
              ),
            ),
          ),
          if (custom && onDelete != null)
            IconButton(
              tooltip: 'حذف التسبيح',
              onPressed: onDelete,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close,
                size: 16,
                color: context.muted,
              ),
            ),
        ],
      ),
    ),
  );
}
