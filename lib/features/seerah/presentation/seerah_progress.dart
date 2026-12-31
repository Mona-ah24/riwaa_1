import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حالة قراءة السيرة: ما قُرئ، وما حُفظ بعلامة، وآخر موضع.
/// تُحفظ على الجهاز ولا تُرسل لأي جهة.
class SeerahProgress extends ChangeNotifier {
  SeerahProgress([this._prefs]);

  final SharedPreferences? _prefs;
  final Set<String> _read = {};
  final Set<String> _bookmarks = {};

  bool isRead(String eventId) =>
      _read.contains(eventId) || (_prefs?.getBool('seerah.read.$eventId') ?? false);

  bool isBookmarked(String eventId) =>
      _bookmarks.contains(eventId) ||
      (_prefs?.getBool('seerah.bookmark.$eventId') ?? false);

  int readCount(Iterable<String> eventIds) =>
      eventIds.where(isRead).length;

  void toggleRead(String eventId) {
    final next = !isRead(eventId);
    _set(_read, eventId, next);
    _prefs?.setBool('seerah.read.$eventId', next);
    notifyListeners();
  }

  void toggleBookmark(String eventId) {
    final next = !isBookmarked(eventId);
    _set(_bookmarks, eventId, next);
    _prefs?.setBool('seerah.bookmark.$eventId', next);
    notifyListeners();
  }

  static void _set(Set<String> target, String id, bool value) {
    if (value) {
      target.add(id);
    } else {
      target.remove(id);
    }
  }

  /// آخر حدث فُتح، لأجل زر المتابعة.
  String? get lastEventId => _prefs?.getString('seerah.last.event');
  String? get lastCategoryId => _prefs?.getString('seerah.last.category');

  void touch(String categoryId, String eventId) {
    _prefs?.setString('seerah.last.event', eventId);
    _prefs?.setString('seerah.last.category', categoryId);
  }
}
