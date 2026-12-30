/// قرارات قائمة التشغيل، منفصلة عن المشغل ليمكن اختبارها.
abstract final class PlaybackQueue {
  static const first = 1;
  static const last = 114;

  /// السورة التالية من نفس القارئ. لا ينتقل لقارئ آخر أبدًا،
  /// ولا ينتقل بلا التشغيل التلقائي.
  static int? next(int surah, {required bool autoplay}) {
    if (!autoplay || surah >= last) return null;
    return surah + 1;
  }

  static int? previous(int surah) => surah <= first ? null : surah - 1;

  /// هل ينتهي التشغيل عند نهاية السورة الحالية؟
  static bool stopsAtEnd(int surah, {required bool autoplay}) =>
      next(surah, autoplay: autoplay) == null;
}
