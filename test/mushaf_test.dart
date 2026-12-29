import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/quran/data/tanzil_repository.dart';
import 'package:riwaa_app/features/quran/presentation/mushaf_view.dart';
import 'package:riwaa_app/features/quran/presentation/reading_preferences.dart';
import 'package:riwaa_app/features/quran/presentation/reading_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TanzilRepository repo;
  setUpAll(() async => repo = await TanzilRepository.load(rootBundle));

  test('٦٠٤ صفحات و٦٢٣٦ آية بلا تكرار، وفهرس الآيات', () {
    final all = [
      for (var n = 1; n <= 604; n++)
        for (final a in repo.page('p$n')!.ayahs) a.offset,
    ];
    expect(all, List.generate(6236, (i) => i));
    expect(repo.page('p605'), isNull);
    for (final (id, page) in [
      ('s1', 1),
      ('a262', 42), // البقرة ٢٥٥
      ('s18', 293),
      ('a6236', 604),
    ]) {
      expect(mushafPageOf(repo, id), page);
    }
  });

  testWidgets('السحب يقلب الصفحة ويحفظ الموضع', (tester) async {
    final reading = ReadingState();
    addTearDown(reading.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: MushafView(
              repository: repo,
              pageId: 'p1',
              settings: ReadingPreferences(),
              reading: reading,
              onList: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(reading.last, 'p2');
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(reading.last, 'p1');
  });
}
