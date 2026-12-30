import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/core/database/app_database.dart';
import 'package:riwaa_app/features/khatmah/data/drift_khatmah_repository.dart';
import 'package:riwaa_app/features/khatmah/domain/khatmah.dart';
import 'package:riwaa_app/features/khatmah/domain/khatmah_plan.dart';
import 'package:riwaa_app/features/khatmah/domain/khatmah_repository.dart';
import 'package:riwaa_app/features/khatmah/presentation/khatmah_controller.dart';
import 'package:riwaa_app/features/khatmah/presentation/khatmah_reminder.dart';

/// بدايات سور وهمية متزايدة تكفي لاختبار المواضع.
QuranPositions fakePositions() => QuranPositions([
  for (var i = 0; i < 114; i++) i * 50,
]);

void main() {
  final createdAt = DateTime(2026, 12, 1, 6);

  test('التوزيع يغطي القرآن كاملًا دون فجوات أو تكرار', () {
    final days = KhatmahPlan.distribute(startOffset: 0, days: 30);
    expect(days.length, 30);
    expect(days.first.from, 0);
    expect(days.last.to, KhatmahPlan.totalAyahs);
    for (var i = 1; i < days.length; i++) {
      expect(days[i].from, days[i - 1].to);
    }
    expect(
      days.fold<int>(0, (sum, day) => sum + day.length),
      KhatmahPlan.totalAyahs,
    );
  });

  test('ختمة من منتصف المصحف تبدأ من موضع البداية', () {
    final days = KhatmahPlan.distribute(startOffset: 3000, days: 10);
    expect(days.first.from, 3000);
    expect(days.last.to, KhatmahPlan.totalAyahs);
  });

  test('أيام التوقف لا تُحتسب في المدة', () {
    final elapsed = KhatmahPlan.elapsedDays(
      createdAt: createdAt,
      now: createdAt.add(const Duration(days: 10)),
      pausedDays: 3,
    );
    expect(elapsed, 7);
  });

  test('التأخر يُحسب من الجدول، وإعادة التوزيع تبدأ من الموضع الحالي', () {
    final schedule = KhatmahPlan.distribute(startOffset: 0, days: 10);
    final expected = KhatmahPlan.expectedOffset(schedule, 4);
    expect(expected, schedule[4].to);
    expect(KhatmahPlan.lag(expected: 100, current: 40), 60);
    expect(KhatmahPlan.lag(expected: 40, current: 100), 0);

    final again = KhatmahPlan.redistribute(
      schedule: schedule,
      elapsed: 4,
      current: 40,
    );
    expect(again.first.from, 40);
    expect(again.length, 6);
  });

  test('قاعدة عدم التكرار: أبعد موضع فقط يُحتسب', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final khatmah = await repository.create(
      name: 'ختمة قراءة ١',
      type: KhatmahType.reading,
      startSurah: 1,
      startAyah: 1,
      startOffset: 0,
      createdAt: createdAt,
      days: 30,
    );
    await repository.record(khatmah.id, offset: 100, surah: 1, ayah: 100, source: 'reading');
    await repository.record(khatmah.id, offset: 100, surah: 1, ayah: 100, source: 'manual');
    await repository.record(khatmah.id, offset: 40, surah: 1, ayah: 40, source: 'manual');

    expect(await repository.currentOffset(khatmah.id, startOffset: 0), 100);
    final log = await repository.log(khatmah.id);
    // سطر البداية + أول تسجيل فقط.
    expect(log.length, 2);
  });

  test('الجدول يُحفظ ويُقرأ بالترتيب', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final khatmah = await repository.create(
      name: 'ختمة استماع',
      type: KhatmahType.listening,
      startSurah: 1,
      startAyah: 1,
      startOffset: 0,
      createdAt: createdAt,
      days: 3,
    );
    await repository.saveSchedule(
      khatmah.id,
      KhatmahPlan.distribute(startOffset: 0, days: 3),
    );
    final schedule = await repository.schedule(khatmah.id);
    expect(schedule.map((d) => d.day).toList(), [0, 1, 2]);
    expect(schedule.last.to, KhatmahPlan.totalAyahs);
  });

  test('الختمة تُكتمل عند آخر آية، وإعادة الختمة تُنشئ نسخة بتقدم صفر', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final controller = KhatmahController(
      repository: repository,
      positions: fakePositions(),
      clock: () => createdAt,
    );
    final khatmah = await controller.create(type: KhatmahType.reading, days: 2);
    expect(controller.all.length, 1);
    expect(controller.all.single.status, KhatmahStatus.active);

    await controller.recordReading(KhatmahPlan.totalAyahs);
    final done = controller.all.firstWhere((k) => k.id == khatmah.id);
    expect(done.status, KhatmahStatus.completed);
    expect(done.completedAt, isNotNull);

    await controller.restart(khatmah.id);
    expect(controller.all.length, 2);
    final copy = controller.all.firstWhere((k) => k.id != khatmah.id);
    expect(copy.status, KhatmahStatus.active);
    expect(controller.viewOf(copy.id)!.current, 0);
    expect(
      controller.all.firstWhere((k) => k.id == khatmah.id).status,
      KhatmahStatus.completed,
    );
  });

  test('ختمة بلا مدة تبدأ من موضعها لا من أول المصحف', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final controller = KhatmahController(
      repository: repository,
      positions: fakePositions(),
      clock: () => createdAt,
    );
    // السورة ٥٠ في المواضع الوهمية تبدأ عند ٤٩ × ٥٠.
    final khatmah = await controller.create(
      type: KhatmahType.reading,
      startSurah: 50,
      startAyah: 1,
    );
    final view = controller.viewOf(khatmah.id)!;
    expect(view.schedule, isEmpty);
    expect(view.start, 2450);
    expect(view.ratio, 0);
    expect(view.remaining, KhatmahPlan.totalAyahs - 2450);
  });

  test('الورد اليومي يحدد المدة والجدول', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final controller = KhatmahController(
      repository: repository,
      positions: fakePositions(),
      clock: () => createdAt,
    );
    final khatmah = await controller.create(
      type: KhatmahType.reading,
      dailyAyahs: 20,
    );
    final view = controller.viewOf(khatmah.id)!;
    expect(khatmah.days, (KhatmahPlan.totalAyahs / 20).ceil());
    expect(view.schedule.length, khatmah.days);
    expect(view.schedule.first.length, 20);
    expect(view.schedule.last.to, KhatmahPlan.totalAyahs);
    expect(view.today?.length, 20);
  });

  test('إنهاء الختمة يدويًا وإعادة ضبطها', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final controller = KhatmahController(
      repository: repository,
      positions: fakePositions(),
      clock: () => createdAt,
    );
    final khatmah = await controller.create(type: KhatmahType.reading, days: 10);
    await controller.recordReading(500);
    expect(controller.viewOf(khatmah.id)!.current, 500);

    await controller.reset(khatmah.id);
    final afterReset = controller.viewOf(khatmah.id)!;
    expect(afterReset.current, 0);
    expect(afterReset.khatmah.status, KhatmahStatus.active);
    expect(afterReset.schedule, isNotEmpty, reason: 'الجدول يبقى بعد الضبط');

    await controller.finish(khatmah.id);
    final done = controller.all.firstWhere((k) => k.id == khatmah.id);
    expect(done.status, KhatmahStatus.completed);
    expect(done.completedAt, isNotNull);
  });

  test('الإيقاف والاستئناف يزيدان أيام التوقف', () async {
    var now = DateTime(2026, 12, 1, 6);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => now);
    final controller = KhatmahController(
      repository: repository,
      positions: fakePositions(),
      clock: () => now,
    );
    final khatmah = await controller.create(type: KhatmahType.reading, days: 10);
    await controller.pause(khatmah.id);
    expect(controller.all.single.status, KhatmahStatus.paused);

    now = now.add(const Duration(days: 3));
    await controller.resume(khatmah.id);
    final resumed = controller.all.single;
    expect(resumed.status, KhatmahStatus.active);
    expect(resumed.pausedDays, 3);
    expect(controller.viewOf(khatmah.id)!.elapsed, 0);
  });

  test('الحذف يزيل الختمة وجدولها وتقدمها', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final khatmah = await repository.create(
      name: 'ختمة',
      type: KhatmahType.reading,
      startSurah: 1,
      startAyah: 1,
      startOffset: 0,
      createdAt: createdAt,
      days: 2,
    );
    await repository.saveSchedule(
      khatmah.id,
      KhatmahPlan.distribute(startOffset: 0, days: 2),
    );
    await repository.delete(khatmah.id);
    expect(await repository.all(), isEmpty);
    expect(await repository.schedule(khatmah.id), isEmpty);
    expect(await repository.log(khatmah.id), isEmpty);
  });

  test('الاستماع يقدّم ختمة الاستماع فقط، والقراءة ختمة القراءة فقط', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftKhatmahRepository(db, clock: () => createdAt);
    final controller = KhatmahController(
      repository: repository,
      positions: fakePositions(),
      clock: () => createdAt,
      reminders: const SilentKhatmahReminder(),
    );
    final reading = await controller.create(type: KhatmahType.reading, days: 5);
    final listening = await controller.create(
      type: KhatmahType.listening,
      days: 5,
    );
    await controller.recordListening(1);
    expect(controller.viewOf(reading.id)!.current, 0);
    expect(controller.viewOf(listening.id)!.current, 50);

    await controller.recordReading(10);
    expect(controller.viewOf(reading.id)!.current, 10);
    expect(controller.viewOf(listening.id)!.current, 50);
  });
}
