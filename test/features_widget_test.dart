import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riwaa_app/features/quran/presentation/reading_preferences.dart';
import 'package:riwaa_app/app/app.dart';
import 'package:riwaa_app/features/azkar/data/bundled_azkar_repository.dart';
import 'package:riwaa_app/features/azkar/presentation/azkar_screens.dart';
import 'package:riwaa_app/features/azkar/presentation/azkar_state.dart';
import 'package:riwaa_app/app/home/home_page.dart';
import 'package:riwaa_app/features/prayer_times/data/aladhan_repository.dart';
import 'package:riwaa_app/features/prayer_times/presentation/prayer_times_screen.dart';
import 'package:riwaa_app/features/quran/presentation/quran_screens.dart';
import 'package:riwaa_app/features/quran/presentation/reading_state.dart';
import 'package:riwaa_app/features/settings/presentation/pages/settings_page.dart';
import 'package:riwaa_app/features/settings/domain/entities/app_settings.dart';
import 'package:riwaa_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:riwaa_app/core/database/app_database.dart';
import 'package:riwaa_app/features/khatmah/presentation/khatmah_reminder.dart';
import 'package:riwaa_app/features/khatmah/presentation/khatmah_screens.dart';
import 'package:riwaa_app/core/widgets/riwaa_widgets.dart';
import 'package:riwaa_app/features/tasbeeh/presentation/tasbeeh_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quran_test.dart' show loadQuran;

class _Settings implements SettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings();
  @override
  Future<void> saveTheme(AppThemePreference theme) async {}
  @override
  Future<void> saveReminders(bool enabled) async {}
}

Future<void> start(
  WidgetTester tester, {
  double width = 390,
  double textScale = 1,
  AppDatabase? database,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final azkar = await tester.runAsync(
    () => BundledAzkarRepository.load(rootBundle),
  );
  await tester.pumpWidget(
    RiwaaApp(
      repository: _Settings(),
      initial: const AppSettings(),
      quran: loadQuran(),
      azkar: azkar!,
      prayerRepository: AlAdhanRepository(
        MockClient((_) async => http.Response('unexpected request', 500)),
      ),
      database: database,
      khatmahReminder: const SilentKhatmahReminder(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> open(WidgetTester tester, String text) async {
  // الصفحة الرئيسية صارت أطول مع بطاقات الصوتيات والختمة والسيرة،
  // فنمرّر حتى يظهر العنصر المطلوب قبل الضغط.
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      120,
      scrollable: find.byType(Scrollable).first,
    );
  }
  final target = finder.last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'all eight screens open in RTL and show real content or an honest unset state',
    (tester) async {
      await start(tester);
      expect(find.byType(HomePage), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(HomePage))),
        TextDirection.rtl,
      );
      expect(
        tester.getCenter(find.text('الرئيسية').last).dx,
        greaterThan(tester.getCenter(find.text('المواقيت').last).dx),
      );
      await open(tester, 'المصحف');
      expect(find.byType(QuranIndexScreen), findsOneWidget);
      expect(find.text('سورة البقرة'), findsWidgets);
      await open(tester, 'فتح القارئ');
      expect(find.byType(QuranReaderScreen), findsOneWidget);
      await tester.tap(find.byTooltip('قائمة آيات'));
      await tester.pumpAndSettle();
      expect(
        find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('الٓمٓ'), findsOneWidget);
      expect(
        find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('حفظ علامة قراءة'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('إزالة علامة القراءة'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(QuranIndexScreen), findsOneWidget);
      await open(tester, 'الرئيسية');
      await open(tester, 'تابع التلاوة');
      expect(find.byType(QuranReaderScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await open(tester, 'الأذكار');
      expect(find.byType(AzkarScreen), findsOneWidget);
      await open(tester, 'أذكار الصباح');
      expect(find.byType(DhikrCounterScreen), findsOneWidget);
      expect(find.textContaining('الذكر ١ من'), findsWidgets);
      await tester.tap(find.byTooltip('إضافة للمفضلة'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('إزالة من المفضلة'), findsOneWidget);
      await open(tester, 'احسب تكرارًا');
      await tester.pump(DhikrCounterScreen.advanceDelay);
      await tester.pumpAndSettle();
      expect(find.textContaining('الذكر ٢ من'), findsWidgets);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await open(tester, 'الأدعية');
      expect(find.text('دعاء لبس الثوب'), findsOneWidget);
      await open(tester, 'السبحة');
      expect(find.byType(TasbeehScreen), findsOneWidget);
      await tester.tap(find.text('٠').first);
      await tester.pump();
      await tester.tap(find.text('١').first);
      await tester.pump();
      expect(
        find.descendant(of: find.byType(CountRing), matching: find.text('٢')),
        findsOneWidget,
      );
      await open(tester, 'المواقيت');
      expect(find.byType(PrayerTimesScreen), findsOneWidget);
      expect(find.text('المواقيت غير متوفرة'), findsOneWidget);
      await open(tester, 'تغيير الموقع');
      expect(find.byType(SettingsPage), findsOneWidget);
      final settingsScroll = find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('استخدام موقع الجهاز'),
        120,
        scrollable: settingsScroll,
      );
      expect(find.text('استخدام موقع الجهاز'), findsOneWidget);
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'تذكيرات الصلاة'),
            )
            .value,
        isFalse,
      );
      await tester.scrollUntilVisible(
        find.text('داكن'),
        -150,
        scrollable: settingsScroll,
      );
      await open(tester, 'داكن');
      expect(
        Theme.of(tester.element(find.byType(SettingsPage))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('320 px with enlarged Arabic text does not overflow', (
    tester,
  ) async {
    await start(tester, width: 320, textScale: 1.55);
    for (final tab in ['المصحف', 'الأذكار', 'السبحة', 'المواقيت', 'الرئيسية']) {
      await open(tester, tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
    await open(tester, 'المصحف');
    await open(tester, 'فتح القارئ');
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await open(tester, 'المواقيت');
    await open(tester, 'تغيير الموقع');
    expect(tester.takeException(), isNull);
  });

  test(
    'persistence restores reading size, count, latest position and azkar preferences',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final session = TasbeehSession(prefs);
      session.increment();
      session.increment();
      session.select(1);
      session.increment();
      session.dispose();
      final restored = TasbeehSession(prefs);
      addTearDown(restored.dispose);
      expect(restored.selected, 1);
      expect(restored.count, 1);
      restored.select(0);
      expect(restored.count, 2);
      restored.reset();
      expect(restored.count, 0);
      final design = ReadingPreferences(prefs)..readingSize = 33;
      addTearDown(design.dispose);
      final restoredDesign = ReadingPreferences(prefs);
      addTearDown(restoredDesign.dispose);
      expect(restoredDesign.readingSize, 33);
      final reader = ReadingState(prefs)
        ..opened('a72')
        ..toggle('s2');
      addTearDown(reader.dispose);
      final restoredReader = ReadingState(prefs);
      addTearDown(restoredReader.dispose);
      expect(restoredReader.last, 'a72');
      expect(restoredReader.bookmarks, {'s2'});
      final az = AzkarState(prefs)
        ..favorite('entry-1')
        ..add(text: 'نص شخصي', repeatCount: 3);
      addTearDown(az.dispose);
      final restoredAz = AzkarState(prefs);
      addTearDown(restoredAz.dispose);
      expect(restoredAz.saved('entry-1'), isTrue);
      expect(restoredAz.personal.single.text, 'نص شخصي');
      expect(restoredAz.personal.single.repeatCount, 3);
    },
  );

  testWidgets('من الرئيسية إلى ختمة جديدة ثم شاشة المتابعة', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await start(tester, database: db);

    await open(tester, 'ختمتي');
    expect(find.text('لا توجد ختمة بعد'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('khatmah-empty-create')));
    await tester.pumpAndSettle();
    expect(find.text('نوع الختمة'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ابدأ الختمة'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الختمة'));
    await tester.pumpAndSettle();

    // شاشة متابعة الختمة الجديدة.
    expect(find.byType(KhatmahDetailScreen), findsOneWidget);
  });
}
