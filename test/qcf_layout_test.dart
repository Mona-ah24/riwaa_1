import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/quran/data/tanzil_repository.dart';
import 'package:riwaa_app/features/quran/domain/qcf_layout.dart';
import 'package:riwaa_app/features/quran/presentation/mushaf_view.dart';

void main() {
  final file = File('assets/quran/qcf_layout.json');
  final skip = file.existsSync()
      ? false
      : 'شغّل tool/build_qcf_layout.dart أولًا';

  test('التخطيط المطبوع: ٦٠٤ صفحات و٦٢٣٦ آية مرة واحدة', () {
    final layout = QcfLayout.parse(file.readAsStringSync());
    final seen = <(int, int)>[];
    for (final page in layout.pages) {
      expect(page.length, inInclusiveRange(1, 15));
      final onPage = <(int, int)>{
        for (final line in page)
          for (final s in line.segments) (s.surah, s.ayah),
      };
      seen.addAll(onPage);
    }
    expect(layout.pages, hasLength(604));
    expect(seen, hasLength(6236));
    expect(seen.toSet(), hasLength(6236));

    final repo = TanzilRepository.fromText(
      File('assets/quran/quran-uthmani.txt').readAsStringSync(),
      File('assets/quran/index.json').readAsStringSync(),
      printed: layout,
    );
    expect([
      for (var n = 1; n <= 604; n++)
        for (final a in repo.page('p$n')!.ayahs) (a.surah, a.number),
    ], seen);
    // a1 = 1:1 ، a262 = 2:255 ، a2141 = 18:1 ، a6236 = 114:6
    for (final (id, page) in [
      ('a1', 1),
      ('a262', 42),
      ('a2141', 293),
      ('a6236', 604),
    ]) {
      expect(mushafPageOf(repo, id), page);
    }
  }, skip: skip);
}
