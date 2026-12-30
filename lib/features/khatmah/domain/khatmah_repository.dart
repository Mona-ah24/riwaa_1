import 'khatmah.dart';

abstract interface class KhatmahRepository {
  Future<List<Khatmah>> all();
  Future<Khatmah> create({
    required String name,
    required KhatmahType type,
    required int startSurah,
    required int startAyah,
    required int startOffset,
    DateTime? createdAt,
    int? days,
    bool reminderEnabled = false,
    int reminderMinute = 300,
  });
  Future<List<KhatmahDay>> schedule(int khatmahId);
  Future<void> saveSchedule(int khatmahId, List<KhatmahDay> days);
  Future<int> currentOffset(int khatmahId, {required int startOffset});
  Future<List<KhatmahProgressEntry>> log(int khatmahId);
  Future<void> record(
    int khatmahId, {
    required int offset,
    required int surah,
    required int ayah,
    required String source,
  });
  Future<void> setStatus(
    int khatmahId,
    KhatmahStatus status, {
    DateTime? pausedAt,
    int? pausedDays,
    DateTime? completedAt,
  });
  Future<void> rename(int khatmahId, String name);
  Future<void> setReminder(
    int khatmahId, {
    required bool enabled,
    required int minute,
  });
  Future<void> delete(int khatmahId);

  /// إعادة ضبط: يُمحى سجل التقدم ويعود للبداية، وتبقى الختمة وجدولها.
  Future<void> resetProgress(
    int khatmahId, {
    required int surah,
    required int ayah,
    required int offset,
  });
}

/// تحويل إزاحة الآية إلى سورة وآية، وبالعكس.
class QuranPositions {
  QuranPositions(this._starts);

  /// إزاحة أول آية في كل سورة (114).
  final List<int> _starts;

  bool get known => _starts.length == 114;

  int offsetOf(int surah, int ayah) {
    if (!known) return 0;
    final start = _starts[(surah - 1).clamp(0, 113)];
    return start + (ayah - 1).clamp(0, 300);
  }

  (int surah, int ayah) of(int offset) {
    if (!known) return (1, offset + 1);
    var surah = 1;
    for (var i = 0; i < _starts.length; i++) {
      if (_starts[i] <= offset) {
        surah = i + 1;
      } else {
        break;
      }
    }
    return (surah, offset - _starts[surah - 1] + 1);
  }

  String label(int offset, String Function(int surah) name) {
    final (surah, ayah) = of(offset);
    return '${name(surah)} · آية $ayah';
  }
}
