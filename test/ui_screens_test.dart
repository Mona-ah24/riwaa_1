import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/app/theme/app_theme.dart';
import 'package:riwaa_app/core/database/app_database.dart';
import 'package:riwaa_app/features/audio/data/audio_settings.dart';
import 'package:riwaa_app/features/audio/data/download_store.dart';
import 'package:riwaa_app/features/audio/domain/audio_repository.dart';
import 'package:riwaa_app/features/audio/domain/reciter.dart';
import 'package:riwaa_app/features/audio/presentation/audio_controller.dart';
import 'package:riwaa_app/features/audio/presentation/audio_screens.dart';
import 'package:riwaa_app/features/khatmah/data/drift_khatmah_repository.dart';
import 'package:riwaa_app/features/khatmah/domain/khatmah.dart';
import 'package:riwaa_app/features/khatmah/domain/khatmah_repository.dart';
import 'package:riwaa_app/features/khatmah/presentation/khatmah_controller.dart';
import 'package:riwaa_app/features/khatmah/presentation/khatmah_screens.dart';
import 'package:riwaa_app/features/seerah/data/drift_seerah_repository.dart';
import 'package:riwaa_app/features/seerah/data/seerah_content.dart';
import 'package:riwaa_app/features/seerah/presentation/seerah_screens.dart';

import 'quran_test.dart' show loadQuran;

class _FakeAudio implements AudioRepository {
  @override
  Future<List<Reciter>> reciters() async => const [];
  @override
  Future<SurahAudio> surahAudio(int reciterId, int surah) async =>
      SurahAudio(Uri.parse('https://example.test/$surah.mp3'));
  @override
  Future<AyahStarts?> ayahStarts(int reciterId, int surah) async =>
      {1: 0, 2: 4000};
}

// صور للمراجعة البصرية، تُكتب فقط إن كان المجلد متاحًا (بيئة البناء هنا).
final _output = Directory('${Directory.systemTemp.path}/riwaa-screens');

Future<void> shoot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  // toImage يحتاج زمنًا حقيقيًا في بيئة الاختبار، والكتابة قد لا تتاح
  // على كل جهاز، فلا تُفشل الاختبار.
  try {
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      _output.createSync(recursive: true);
      File('${_output.path}/$name.png').writeAsBytesSync(
        data!.buffer.asUint8List(),
      );
    });
  } on Exception {
    // لا صور، لكن التحقق من التخطيط تم.
  }
}

Future<void> show(
  WidgetTester tester,
  Widget page, {
  double width = 390,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      theme: AppTheme.light,
      home: RepaintBoundary(child: page),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late KhatmahController khatmah;
  late DriftSeerahRepository seerah;
  late AudioController audio;
  late Directory downloadsRoot;

  setUp(() async {
    downloadsRoot = await Directory.systemTemp.createTemp('riwaa-ui');
    db = AppDatabase(NativeDatabase.memory());
    khatmah = KhatmahController(
      repository: DriftKhatmahRepository(db),
      positions: QuranPositions([for (var i = 0; i < 114; i++) i * 50]),
      clock: () => DateTime(2026, 12, 20),
    );
    khatmah.surahName = (surah) => 'السورة $surah';
    await khatmah.create(type: KhatmahType.reading, days: 30);
    await khatmah.create(type: KhatmahType.listening, days: 30);
    await khatmah.recordReading(200);

    seerah = DriftSeerahRepository(db);
    await seerah.ensureLoaded(
      SeerahContent.parse(File('assets/seerah/seerah.json').readAsStringSync()),
    );
    audio = AudioController(
      settings: AudioSettings(null),
      repository: _FakeAudio(),
      downloads: DownloadManager(root: () async => downloadsRoot),
    )..surahName = (surah) => 'الكهف';
    audio.selectReciter(audio.reciters.first);
  });

  tearDown(() async {
    audio.dispose();
    await db.close();
    if (await downloadsRoot.exists()) await downloadsRoot.delete(recursive: true);
  });

  testWidgets('شاشة الصوتيات تُرسم بلا تجاوز', (tester) async {
    await show(
      tester,
      AudioScreen(controller: audio, quran: loadQuran()),
    );
    expect(find.text('الصوتيات'), findsOneWidget);
    expect(find.text('السور'), findsOneWidget);
    await shoot(tester, 'audio-surahs');
  });

  testWidgets('تبويب القراء والتحميلات', (tester) async {
    await show(tester, AudioScreen(controller: audio, quran: loadQuran()));
    await tester.tap(find.text('القراء'));
    await tester.pumpAndSettle();
    expect(find.textContaining('مشاري'), findsWidgets);
    await shoot(tester, 'audio-reciters');
    await tester.tap(find.text('التحميلات'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد سور محمّلة'), findsOneWidget);
    await shoot(tester, 'audio-downloads-empty');
  });

  testWidgets('شاشة الختمات والإعداد بلا تجاوز', (tester) async {
    await show(tester, KhatmahListScreen(controller: khatmah));
    expect(find.text('ختمتي'), findsOneWidget);
    await shoot(tester, 'khatmah-list');
    await show(
      tester,
      KhatmahSetupScreen(controller: khatmah, onCreated: (_) {}),
    );
    expect(find.byType(KhatmahSetupScreen), findsOneWidget);
    await shoot(tester, 'khatmah-setup');
  });

  testWidgets('تفاصيل الختمة', (tester) async {
    await show(
      tester,
      KhatmahDetailScreen(
        controller: khatmah,
        khatmahId: khatmah.all.first.id,
      ),
    );
    expect(find.text('ورد اليوم'), findsOneWidget);
    await shoot(tester, 'khatmah-detail');
  });

  testWidgets('السيرة النبوية بمراحلها وحدثها', (tester) async {
    await show(tester, SeerahHomeScreen(repository: seerah));
    expect(find.text('السيرة النبوية'), findsWidgets);
    await shoot(tester, 'seerah-home');
    final categories = await seerah.categories();
    final event = categories
        .expand((c) => c.events)
        .firstWhere((e) => e.title.contains('بدر'));
    await show(tester, SeerahEventScreen(event: event));
    expect(find.byType(SeerahEventScreen), findsOneWidget);
    expect(find.text(event.title), findsWidgets);
    await shoot(tester, 'seerah-event');
    await show(tester, SeerahLibraryScreen(repository: seerah));
    expect(find.byType(SeerahLibraryScreen), findsOneWidget);
    await shoot(tester, 'seerah-library');
  });

  testWidgets('كل الشاشات الجديدة تصمد مع نص مكبّر وعرض ضيق', (tester) async {
    await show(
      tester,
      AudioScreen(controller: audio, quran: loadQuran()),
      width: 320,
      textScale: 1.3,
    );
    await show(
      tester,
      KhatmahListScreen(controller: khatmah),
      width: 320,
      textScale: 1.3,
    );
    await show(
      tester,
      SeerahHomeScreen(repository: seerah),
      width: 320,
      textScale: 1.3,
    );
  });
}
