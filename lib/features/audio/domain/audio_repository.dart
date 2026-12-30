import 'reciter.dart';

/// رابط تشغيل سورة كاملة عند قارئ.
class SurahAudio {
  const SurahAudio(this.url, {this.fileSize});
  final Uri url;
  final int? fileSize;
}

/// توقيتات الآيات داخل ملف السورة: رقم الآية ← بدايتها بالمللي ثانية.
typedef AyahStarts = Map<int, int>;

abstract interface class AudioRepository {
  /// قائمة المصدر (قد تفشل بلا إنترنت؛ التطبيق يستخدم نسخته المدمجة).
  Future<List<Reciter>> reciters();

  Future<SurahAudio> surahAudio(int reciterId, int surah);

  /// null يعني أن المصدر لا يوفر توقيتات لهذه السورة، فيُخفى خيار البدء من آية.
  Future<AyahStarts?> ayahStarts(int reciterId, int surah);
}

class AudioException implements Exception {
  const AudioException(this.message);
  final String message;
  @override
  String toString() => message;
}
