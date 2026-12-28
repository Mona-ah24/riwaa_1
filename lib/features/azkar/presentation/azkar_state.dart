import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AzkarState extends ChangeNotifier {
  AzkarState([this._prefs])
    : _saved = {...?_prefs?.getStringList('azkar.saved')},
      _personal = [...?_prefs?.getStringList('azkar.personal')];
  final SharedPreferences? _prefs;
  final Set<String> _saved;
  final List<String> _personal;
  final Map<String, int> _counts = {};
  bool saved(String id) => _saved.contains(id);
  int count(String key) =>
      _counts[key] ?? _prefs?.getInt('azkar.count.$key') ?? 0;

  /// يزيد العدّاد دون تجاوز الهدف، ويعيد true في الزيادة التي تُكمله فقط.
  bool increment(String key, int target) {
    final next = count(key) + 1;
    if (next > target) return false;
    _setCount(key, next);
    return next == target;
  }

  void resetCount(String key) => _setCount(key, 0);

  void _setCount(String key, int value) {
    _counts[key] = value;
    _prefs?.setInt('azkar.count.$key', value);
    notifyListeners();
  }

  List<String> get personal => List.unmodifiable(_personal);
  void favorite(String id) {
    if (!_saved.add(id)) _saved.remove(id);
    _prefs?.setStringList('azkar.saved', _saved.toList());
    notifyListeners();
  }

  void add(String text) {
    final value = text.trim();
    if (value.isEmpty || _personal.contains(value)) return;
    _personal.add(value);
    _savePersonal();
  }

  void remove(String text) {
    _personal.remove(text);
    _savePersonal();
  }

  void _savePersonal() {
    _prefs?.setStringList('azkar.personal', _personal);
    notifyListeners();
  }
}
