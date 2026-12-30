import 'qcf_layout.dart';

enum QuranIndexKind { surah, juz, hizb, page }

class QuranIndexEntry {
  const QuranIndexEntry(this.label, this.pageId, {this.detail});
  final String label;
  final String pageId;
  final String? detail;
}

class QuranAyah {
  const QuranAyah(
    this.surah,
    this.number,
    this.text,
    this.offset, {
    this.openingLength = 0,
  });
  final int surah, number, offset, openingLength;
  final String text;
  String? get opening =>
      openingLength == 0 ? null : text.substring(0, openingLength);
  String get verse =>
      openingLength == 0 ? text : text.substring(openingLength + 1);
}

class QuranPage {
  const QuranPage(
    this.id,
    this.title,
    this.ayahs, {
    this.previousId,
    this.nextId,
  });
  final String id, title;
  final Iterable<QuranAyah> ayahs;
  final String? previousId, nextId;
}

abstract interface class QuranRepository {
  List<QuranIndexEntry> index(QuranIndexKind kind);
  QuranPage? page(String? id);
  List<QuranIndexEntry> searchAyahs(String query);
  String surahName(int number);
  QcfLayout? get printed;
}
