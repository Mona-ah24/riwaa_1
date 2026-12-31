import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/personal_dhikr.dart';

class AzkarState extends ChangeNotifier {
  AzkarState([this._prefs])
    : _saved = {...?_prefs?.getStringList('azkar.saved')},
      _personal = _loadPersonal(_prefs);
  static const _personalKey = 'azkar.personal.v2';
  final SharedPreferences? _prefs;
  final Set<String> _saved;
  final List<PersonalDhikr> _personal;
  final Map<String, int> _counts = {};
  void Function(String key)? onCompleted;
  bool saved(String id) => _saved.contains(id);
  int count(String key) =>
      _counts[key] ?? _prefs?.getInt('azkar.count.$key') ?? 0;

  /// يزيد العدّاد دون تجاوز الهدف، ويعيد true في الزيادة التي تُكمله فقط.
  bool increment(String key, int target) {
    final next = count(key) + 1;
    if (next > target) return false;
    _setCount(key, next);
    if (next == target) onCompleted?.call(key);
    return next == target;
  }

  void resetCount(String key) => _setCount(key, 0);

  /// يصفّر العدّادات التي بلغت هدفها عند فتح الشاشة، بلا إشعار.
  void normalizeCounts(String category, Map<String, int> targets) {
    for (final entry in targets.entries) {
      final key = '$category/${entry.key}';
      if (count(key) >= entry.value) {
        _counts[key] = 0;
        _prefs?.setInt('azkar.count.$key', 0);
      }
    }
  }

  final Map<String, Set<String>> _done = {};

  /// الأذكار المكتملة في تصنيف (تُحفظ لتبقى بعد إغلاق التطبيق).
  Set<String> doneIn(String category) =>
      _done[category] ??= {
        ...?_prefs?.getStringList('azkar.done.$category'),
      };

  bool isDone(String category, String id) => doneIn(category).contains(id);

  void markDone(String category, String id) {
    final set = doneIn(category);
    if (set.add(id)) {
      _prefs?.setStringList('azkar.done.$category', set.toList());
    }
  }

  void unmarkDone(String category, String id) {
    final set = doneIn(category);
    if (set.remove(id)) {
      _prefs?.setStringList('azkar.done.$category', set.toList());
    }
  }

  void clearDone(String category) {
    _done[category] = <String>{};
    _prefs?.remove('azkar.done.$category');
  }

  final Map<String, String> _last = {};
  String? lastItem(String category) =>
      _last[category] ?? _prefs?.getString('azkar.last.$category');

  void remember(String category, String id) {
    _last[category] = id;
    _prefs?.setString('azkar.last.$category', id);
  }

  /// يصفّر تصنيفًا مكتملًا وينسى موضعه. بلا notifyListeners لأنه يُستدعى
  /// أثناء فتح الشاشة.
  void restart(String category, Iterable<String> ids) {
    for (final id in ids) {
      _counts['$category/$id'] = 0;
      _prefs?.setInt('azkar.count.$category/$id', 0);
    }
    _last.remove(category);
    _prefs?.remove('azkar.last.$category');
  }

  void _setCount(String key, int value) {
    _counts[key] = value;
    _prefs?.setInt('azkar.count.$key', value);
    notifyListeners();
  }

  List<PersonalDhikr> get personal => List.unmodifiable(_personal);
  void favorite(String id) {
    if (!_saved.add(id)) _saved.remove(id);
    _prefs?.setStringList('azkar.saved', _saved.toList());
    notifyListeners();
  }

  /// يعيد false دون حفظ إذا كان النص فارغًا أو العدد غير موجب.
  bool add({
    required String text,
    required int repeatCount,
    String description = '',
  }) {
    if (text.trim().isEmpty || repeatCount <= 0) return false;
    final now = DateTime.now();
    var stamp = now.microsecondsSinceEpoch;
    while (_personal.any((x) => x.id == 'personal-$stamp')) {
      stamp++;
    }
    _personal.add(
      PersonalDhikr(
        id: 'personal-$stamp',
        text: text.trim(),
        repeatCount: repeatCount,
        description: description.trim(),
        createdAt: now,
        updatedAt: now,
      ),
    );
    _savePersonal();
    return true;
  }

  bool update(
    String id, {
    required String text,
    required int repeatCount,
    String description = '',
  }) {
    final index = _personal.indexWhere((x) => x.id == id);
    if (index < 0 || text.trim().isEmpty || repeatCount <= 0) return false;
    _personal[index] = PersonalDhikr(
      id: id,
      text: text.trim(),
      repeatCount: repeatCount,
      description: description.trim(),
      createdAt: _personal[index].createdAt,
      updatedAt: DateTime.now(),
    );
    _savePersonal();
    return true;
  }

  void delete(String id) {
    _personal.removeWhere((x) => x.id == id);
    if (_saved.remove(id)) {
      _prefs?.setStringList('azkar.saved', _saved.toList());
    }
    for (final key in ['personal/$id', 'favorites/$id']) {
      _counts.remove(key);
      _prefs?.remove('azkar.count.$key');
    }
    _savePersonal();
  }

  void _savePersonal() {
    _prefs?.setString(
      _personalKey,
      jsonEncode([for (final item in _personal) item.toJson()]),
    );
    notifyListeners();
  }

  static List<PersonalDhikr> _loadPersonal(SharedPreferences? prefs) {
    final stored = prefs?.getString(_personalKey);
    if (stored != null) {
      try {
        return [
          for (final item in jsonDecode(stored) as List)
            PersonalDhikr.fromJson(item as Map<String, dynamic>),
        ];
      } catch (_) {
        debugPrint('Riwaa could not read personal azkar');
      }
    }
    // النصوص المحفوظة بالصيغة القديمة تبقى، دون اختراع عدد لها.
    final old = prefs?.getStringList('azkar.personal') ?? const [];
    final epoch = DateTime.utc(1970);
    return [
      for (var i = 0; i < old.length; i++)
        PersonalDhikr(
          id: 'personal-legacy-$i',
          text: old[i],
          createdAt: epoch,
          updatedAt: epoch,
        ),
    ];
  }
}
