import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/quran/data/tanzil_repository.dart';
import 'package:riwaa_app/features/quran/domain/quran_repository.dart';

String quranAsset(String name) => File('assets/quran/$name').readAsStringSync();
TanzilRepository loadQuran() => TanzilRepository.fromText(
  quranAsset('quran-uthmani.txt'),
  quranAsset('index.json'),
);

void main() {
  final quran = loadQuran();
  test(
    'every numbered verse appears exactly once and every surah count matches',
    () {
      const counts = [
        7,
        286,
        200,
        176,
        120,
        165,
        206,
        75,
        129,
        109,
        123,
        111,
        43,
        52,
        99,
        128,
        111,
        110,
        98,
        135,
        112,
        78,
        118,
        64,
        77,
        227,
        93,
        88,
        69,
        60,
        34,
        30,
        73,
        54,
        45,
        83,
        182,
        88,
        75,
        85,
        54,
        53,
        89,
        59,
        37,
        35,
        38,
        29,
        18,
        45,
        60,
        49,
        62,
        55,
        78,
        96,
        29,
        22,
        24,
        13,
        14,
        11,
        11,
        18,
        12,
        12,
        30,
        52,
        52,
        44,
        28,
        28,
        20,
        56,
        40,
        31,
        50,
        40,
        46,
        42,
        29,
        19,
        36,
        25,
        22,
        17,
        19,
        26,
        30,
        20,
        15,
        21,
        11,
        8,
        8,
        19,
        5,
        8,
        8,
        11,
        11,
        8,
        3,
        9,
        5,
        4,
        7,
        3,
        6,
        3,
        5,
        4,
        5,
        6,
      ];
      final entries = quran.index(QuranIndexKind.surah);
      expect(entries.length, 114);
      final rows = [for (final e in entries) ...quran.page(e.pageId)!.ayahs];
      expect(rows.length, 6236);
      for (var i = 0; i < counts.length; i++) {
        expect(
          quran.page('s${i + 1}')!.ayahs.length,
          counts[i],
          reason: 'Surah ${i + 1}',
        );
      }
      final raw = quranAsset('quran-uthmani.txt')
          .split('\n')
          .map((x) => x.replaceFirst(RegExp(r'\r$'), ''))
          .where((x) => x.isNotEmpty && !x.startsWith('#'))
          .toList();
      expect(rows.map((a) => '${a.surah}|${a.number}|${a.text}'), raw);
    },
  );
  test('basmala display keeps the original wording and numbering', () {
    expect(quran.page('s1')!.ayahs.first.opening, isNull);
    expect(quran.page('s2')!.ayahs.first.verse, 'الٓمٓ');
    expect(
      quran.page('s2')!.ayahs.first.opening,
      quran.page('s1')!.ayahs.first.verse,
    );
    expect(quran.page('s9')!.ayahs.first.opening, isNull);
    expect(quran.page('s95')!.ayahs.first.opening, startsWith('بِّ'));
    expect(quran.page('s97')!.ayahs.first.opening, startsWith('بِّ'));
    expect(quran.page('s114')!.ayahs.last.verse, 'مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ');
  });
  test('partition navigation joins all ayahs and handles invalid routes', () {
    for (final e in {
      QuranIndexKind.juz: 30,
      QuranIndexKind.hizb: 60,
      QuranIndexKind.page: 604,
    }.entries) {
      final index = quran.index(e.key);
      expect(index.length, e.value);
      expect(
        index
            .expand((row) => quran.page(row.pageId)!.ayahs)
            .map((x) => x.offset),
        List.generate(6236, (i) => i),
      );
      expect(quran.page(index.first.pageId)!.previousId, isNull);
      expect(quran.page(index.last.pageId)!.nextId, isNull);
    }
    expect(quran.page('p605'), isNull);
    expect(quran.page('s0'), isNull);
    expect(quran.page('something'), isNull);
  });
  test('search ignores ordinary marks without mutating text', () {
    final results = quran.searchAyahs('إِيَّاكَ نَعْبُدُ');
    expect(results.first.pageId, 'a5');
    expect(quran.searchAyahs('اياك نعبد').first.pageId, 'a5');
    expect(
      quran.page('a5')!.ayahs.single.verse,
      'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
    );
    expect(quran.searchAyahs('1'), isEmpty);
  });
}
