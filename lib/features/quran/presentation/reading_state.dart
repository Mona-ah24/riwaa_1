import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReadingState extends ChangeNotifier {
  ReadingState([this._prefs])
    : _last = _prefs?.getString('reader.last'),
      _marked = {...?_prefs?.getStringList('reader.bookmarks')};
  final SharedPreferences? _prefs;
  String? _last;
  void Function(List<int> ayahs, List<int> surahs)? onRead;
  final Set<String> _marked;
  String? get last => _last;
  Set<String> get bookmarks => Set.unmodifiable(_marked);
  void opened(String id) {
    if (_last == id) return;
    _last = id;
    _prefs?.setString('reader.last', id);
    notifyListeners();
  }

  void toggle(String id) {
    if (!_marked.add(id)) _marked.remove(id);
    _prefs?.setStringList('reader.bookmarks', _marked.toList());
    notifyListeners();
  }
}
