import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReadingPreferences extends ChangeNotifier {
  ReadingPreferences([this._prefs])
    : _size = (_prefs?.getDouble('quran.fontSize') ?? 26)
          .clamp(18, 38)
          .toDouble();

  final SharedPreferences? _prefs;
  double _size;
  late bool _mushaf = _prefs?.getString('quran.view') != 'list';
  bool get mushaf => _mushaf;
  set mushaf(bool value) {
    _mushaf = value;
    _prefs?.setString('quran.view', value ? 'mushaf' : 'list');
    notifyListeners();
  }
  late bool _madani = _prefs?.getString('quran.font') != 'amiri';
  bool get madani => _madani;
  set madani(bool value) {
    _madani = value;
    _prefs?.setString('quran.font', value ? 'madani' : 'amiri');
    notifyListeners();
  }

  double get readingSize => _size;

  set readingSize(double value) {
    if (_size == value) return;
    _size = value;
    _prefs?.setDouble('quran.fontSize', value);
    notifyListeners();
  }
}
