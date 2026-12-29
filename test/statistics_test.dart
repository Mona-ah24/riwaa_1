import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/core/database/app_database.dart';
import 'package:riwaa_app/features/statistics/data/activity_log.dart';
import 'package:riwaa_app/features/statistics/domain/summary.dart';
import 'package:riwaa_app/features/statistics/presentation/reading_tracker.dart';

void main() {
  test('بلا تكرار، وتسبيح اليوم في سطر واحد', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final log = ActivityLog(db, clock: () => DateTime(2026, 12, 29));
    await log.once('dhikr', 'morning/a');
    await log.once('dhikr', 'morning/a');
    for (var i = 0; i < 20; i++) {
      await log.add('tasbeeh', '0');
    }
    final rows = await log.watch().first;
    expect(rows.length, 2);
    expect(totals(rows, DateTime(2026, 12, 29))['tasbeeh'], 20);
    expect(totals(rows, DateTime(2026, 12, 29))['dhikr'], 1);
  });

  test('اليوم والأسبوع والشهر على تواريخ ثابتة', () {
    final now = DateTime(2026, 12, 29); // الثلاثاء
    const rows = <Entry>[
      (type: 'ayah', value: 1, day: '2026-12-29'),
      (type: 'ayah', value: 2, day: '2026-12-26'), // السبت
      (type: 'ayah', value: 4, day: '2026-12-25'),
      (type: 'ayah', value: 8, day: '2026-11-30'),
    ];
    int sum(DateTime? from) => totals(rows, now, from: from)['ayah']!;
    expect(sum(now), 1);
    expect(sum(weekStart(now)), 3);
    expect(sum(DateTime(2026, 12)), 7);
    expect(sum(null), 15);
  });

  testWidgets('لا تُحتسب القراءة قبل المدة', (tester) async {
    var reads = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ReadingTracker(
          ayahCount: 3,
          onRead: () => reads++,
          child: ListView(children: const [Text('نص')]),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(reads, 0);
    await tester.pump(const Duration(seconds: 4));
    expect(reads, 1);
  });
}
