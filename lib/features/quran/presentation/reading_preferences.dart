import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReadingPreferences extends ChangeNotifier {
  ReadingPreferences([this._prefs])
    : _size = (_prefs?.getDouble('quran.fontSize') ?? 26)
          .clamp(18, 38)
          .toDouble();

  final SharedPreferences? _prefs;
  double _size;
  double get readingSize => _size;

  set readingSize(double value) {
    if (_size == value) return;
    _size = value;
    _prefs?.setDouble('quran.fontSize', value);
    notifyListeners();
  }
}
