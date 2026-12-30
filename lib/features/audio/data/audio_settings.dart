import 'package:shared_preferences/shared_preferences.dart';

/// موضع محفوظ للمشغل: القارئ والسورة وموضع التوقف.
class PlaybackResume {
  const PlaybackResume({
    required this.reciterId,
    required this.surah,
    this.position = Duration.zero,
  });
  final int reciterId;
  final int surah;
  final Duration position;
}

/// تفضيلات المشغل وحالته في التخزين المحلي.
class AudioSettings {
  AudioSettings([this._prefs]);
  final SharedPreferences? _prefs;

  static const _favorite = 'audio.favoriteReciter';
  static const _autoplay = 'audio.autoplay';
  static const _resumeReciter = 'audio.lastReciter';
  static const _resumeSurah = 'audio.lastSurah';
  static const _resumePosition = 'audio.lastPosition';

  /// قارئ مفضّل واحد، أو null.
  int? get favorite => _prefs?.getInt(_favorite);

  Future<void> setFavorite(int? id) async {
    if (id == null) {
      await _prefs?.remove(_favorite);
    } else {
      await _prefs?.setInt(_favorite, id);
    }
  }

  bool get autoplay => _prefs?.getBool(_autoplay) ?? true;

  Future<void> setAutoplay(bool value) async =>
      _prefs?.setBool(_autoplay, value);

  PlaybackResume? get resume {
    final reciter = _prefs?.getInt(_resumeReciter);
    final surah = _prefs?.getInt(_resumeSurah);
    if (reciter == null || surah == null) return null;
    return PlaybackResume(
      reciterId: reciter,
      surah: surah,
      position: Duration(milliseconds: _prefs?.getInt(_resumePosition) ?? 0),
    );
  }

  Future<void> saveResume(int reciterId, int surah, Duration position) async {
    await _prefs?.setInt(_resumeReciter, reciterId);
    await _prefs?.setInt(_resumeSurah, surah);
    await _prefs?.setInt(_resumePosition, position.inMilliseconds);
  }
}
