import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/app/theme/app_theme.dart';
import 'package:riwaa_app/core/widgets/riwaa_widgets.dart';
import 'package:riwaa_app/features/azkar/domain/azkar_repository.dart';
import 'package:riwaa_app/features/azkar/presentation/azkar_screens.dart';
import 'package:riwaa_app/features/azkar/presentation/azkar_state.dart';
import 'package:riwaa_app/features/tasbeeh/presentation/tasbeeh_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository implements AzkarRepository {
  const _Repository(this.list);
  final List<Dhikr> list;
  @override
  List<Dhikr> items({required String categoryId}) => list;
  @override
  List<AzkarCategory> categories() => const [];
}

Future<void> show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(400, 1200);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );
}

Future<void> tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pump();
}

Finder ring(String value) =>
    find.descendant(of: find.byType(CountRing), matching: find.text(value));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('السبحة: الرقم والزر يزيدان واحدًا لكل ضغطة', (tester) async {
    final session = TasbeehSession();
    addTearDown(session.dispose);
    await show(tester, TasbeehScreen(session: session));

    await tester.tap(ring('٠'));
    await tester.pump();
    expect(session.count, 1);

    await tester.tap(ring('١'));
    await tester.pump();
    expect(session.count, 2);
  });

  testWidgets('العدّ يكتمل ثم يصفّر وينتقل مرة واحدة', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final state = AzkarState(prefs);
    addTearDown(state.dispose);
    const repository = _Repository([
      Dhikr(id: 'a', text: 'نص أول', target: 2),
      Dhikr(id: 'b', text: 'نص ثان', target: 1),
      Dhikr(id: 'c', text: 'نص ثالث', target: 1),
    ]);
    await show(
      tester,
      DhikrCounterScreen(
        repository: repository,
        state: state,
        categoryId: 'morning',
      ),
    );

    await tap(tester, 'نص أول');
    expect(state.count('morning/a'), 1);
    await tap(tester, 'نص أول');
    expect(ring('٢'), findsOneWidget);
    expect(find.text('اكتمل'), findsOneWidget);

    // ضغطة زائدة أثناء المهلة
    await tap(tester, 'نص أول');
    expect(state.count('morning/a'), 2);

    await tester.pump(DhikrCounterScreen.advanceDelay);
    expect(state.count('morning/a'), 0);
    expect(find.text('نص ثان'), findsOneWidget);
    await tester.pump(DhikrCounterScreen.advanceDelay * 2);
    expect(find.text('نص ثان'), findsOneWidget);
    expect(state.count('morning/b'), 0);

    await tester.pumpAndSettle();
    expect(find.text('السابق'), findsNothing);
    expect(find.text('التالي'), findsNothing);
    await tester.fling(find.text('نص ثان'), const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(ring('٠'), findsOneWidget);
    await tester.pump(DhikrCounterScreen.advanceDelay * 2);
    expect(find.text('نص أول'), findsOneWidget);

    final restored = AzkarState(prefs);
    addTearDown(restored.dispose);
    expect(restored.count('morning/a'), 0);
    expect(restored.count('evening/a'), 0);

    await tester.pumpAndSettle();
    // الإكمال السابق يبقى محفوظًا، فالتصفير أولًا ثم العدّ من جديد.
    await tap(tester, 'تصفير العداد');
    await tap(tester, 'نص أول');
    expect(ring('١'), findsOneWidget);
    await tap(tester, 'تصفير العداد');
    expect(ring('٠'), findsOneWidget);
    expect(state.count('morning/a'), 0);
  });

  testWidgets('لا عدّاد ولا انتقال لنص بلا عدد', (tester) async {
    final state = AzkarState();
    addTearDown(state.dispose);
    await show(
      tester,
      DhikrCounterScreen(
        repository: const _Repository([
          Dhikr(id: 'a', text: 'نص أول'),
          Dhikr(id: 'b', text: 'نص ثان'),
        ]),
        state: state,
        categoryId: 'wake',
      ),
    );

    await tap(tester, 'نص أول');
    await tester.pump(DhikrCounterScreen.advanceDelay * 2);

    expect(find.text('نص أول'), findsOneWidget);
    expect(find.byType(CountRing), findsNothing);
    expect(find.text('احسب تكرارًا'), findsNothing);
    expect(find.text('تصفير العداد'), findsNothing);
    expect(state.count('wake/a'), 0);
  });

  for (final category in ['morning', 'personal']) {
    testWidgets('الدائرة تحسب مرة واحدة وتقف وتنتقل: $category', (
      tester,
    ) async {
      final state = AzkarState()
        ..add(text: 'نص أول', repeatCount: 2)
        ..add(text: 'نص ثان', repeatCount: 1);
      addTearDown(state.dispose);
      await show(
        tester,
        DhikrCounterScreen(
          repository: const _Repository([
            Dhikr(id: 'a', text: 'نص أول', target: 2),
            Dhikr(id: 'b', text: 'نص ثان', target: 1),
          ]),
          state: state,
          categoryId: category,
        ),
      );
      final id = category == 'personal' ? state.personal.first.id : 'a';
      final key = '$category/$id';

      // داخل الدائرة بعيدًا عن الرقم والنص.
      final center = tester.getCenter(find.byType(CountRing));
      await tester.tapAt(center + const Offset(55, 0));
      await tester.pump();
      expect(state.count(key), 1);

      await tester.tapAt(center);
      await tester.pump();
      await tester.tapAt(center);
      await tester.pump();
      expect(state.count(key), 2);

      await tester.pump(DhikrCounterScreen.advanceDelay);
      expect(find.text('نص ثان'), findsOneWidget);
    });
  }

  for (final category in ['morning', 'personal']) {
    testWidgets('اكتمال التصنيف يبدأ من أول ذكر: $category', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final state = AzkarState(prefs)
        ..add(text: 'نص أول', repeatCount: 1)
        ..add(text: 'نص ثان', repeatCount: 2);
      addTearDown(state.dispose);
      const repository = _Repository([
        Dhikr(id: 'a', text: 'نص أول', target: 1),
        Dhikr(id: 'b', text: 'نص ثان', target: 2),
      ]);
      final ids = category == 'personal'
          ? state.personal.map((x) => x.id).toList()
          : ['a', 'b'];
      Future<void> reopen() => show(
        tester,
        DhikrCounterScreen(
          key: UniqueKey(),
          repository: repository,
          state: state,
          categoryId: category,
        ),
      );

      await reopen();
      await tap(tester, 'احسب تكرارًا');
      await tester.pump(DhikrCounterScreen.advanceDelay);
      await tap(tester, 'احسب تكرارًا');

      // غير مكتمل: نفس الذكر ونفس العدّاد.
      await reopen();
      expect(find.text('نص ثان'), findsOneWidget);
      expect(ring('١'), findsOneWidget);

      await tap(tester, 'احسب تكرارًا');
      expect(ring('٢'), findsOneWidget);
      await tester.pump(DhikrCounterScreen.advanceDelay);
      expect(ring('٠'), findsOneWidget);

      await reopen();
      expect(find.text('نص أول'), findsOneWidget);
      expect(ring('٠'), findsOneWidget);
      for (final id in ids) {
        expect(state.count('$category/$id'), 0);
      }
    });
  }

  testWidgets('السحب يتنقل بين التسبيحات ويدور ويحفظ العدّ', (tester) async {
    final session = TasbeehSession();
    addTearDown(session.dispose);
    await show(tester, TasbeehScreen(session: session));
    final last = TasbeehSession.phrases.length - 1;

    Future<void> swipe(double dx) async {
      await tester.fling(find.text('التسبيحة الحالية'), Offset(dx, 0), 1000);
      await tester.pumpAndSettle();
    }

    await tester.tap(ring('٠'));
    await tester.pump();
    await swipe(-200); // لليسار: التالية
    expect(session.selected, 1);
    expect(session.count, 0);

    await swipe(200);
    expect(session.selected, 0);
    expect(session.count, 1);

    await swipe(200); // من الأولى إلى الأخيرة
    expect(session.selected, last);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('tasbeeh-current'))).data,
      TasbeehSession.phrases[last],
    );
    await swipe(-200);
    expect(session.selected, 0);
    expect(session.count, 1);
  });

  testWidgets('السحب على بطاقة نص بلا عدد ينتقل دون دوران', (tester) async {
    final state = AzkarState();
    addTearDown(state.dispose);
    await show(
      tester,
      DhikrCounterScreen(
        repository: const _Repository([
          Dhikr(id: 'a', text: 'نص أول'),
          Dhikr(id: 'b', text: 'نص ثان'),
        ]),
        state: state,
        categoryId: 'wake',
      ),
    );
    Future<void> swipe(String text, double dx) async {
      await tester.fling(find.text(text), Offset(dx, 0), 1000);
      await tester.pumpAndSettle();
    }

    await swipe('نص أول', -200); // لليسار: لا شيء قبل الأول
    expect(find.text('نص أول'), findsOneWidget);
    await swipe('نص أول', 200); // لليمين: التالي
    expect(find.text('نص ثان'), findsOneWidget);
    await swipe('نص ثان', 200); // لليمين: لا شيء بعد الأخير
    expect(find.text('نص ثان'), findsOneWidget);
    await swipe('نص ثان', -200); // لليسار: السابق
    expect(find.text('نص أول'), findsOneWidget);
    expect(state.count('wake/a'), 0);
  });

  const pair = _Repository([
    Dhikr(id: 'a', text: 'نص أول', target: 2),
    Dhikr(id: 'b', text: 'نص ثان', target: 3),
  ]);

  Future<AzkarState> openPair(
    WidgetTester tester,
    Map<String, Object> saved,
  ) async {
    SharedPreferences.setMockInitialValues(saved);
    final state = AzkarState(await SharedPreferences.getInstance());
    addTearDown(state.dispose);
    await show(
      tester,
      DhikrCounterScreen(
        repository: pair,
        state: state,
        categoryId: 'morning',
      ),
    );
    return state;
  }

  testWidgets('العدّاد يبدأ من صفر عند الدخول', (tester) async {
    await openPair(tester, {'azkar.count.morning/a': 2});
    expect(ring('٠'), findsOneWidget);
    expect(find.text('اكتمل'), findsNothing);
  });

  testWidgets('العدّ الجزئي يبقى عند الدخول', (tester) async {
    await openPair(tester, {'azkar.count.morning/a': 1});
    expect(ring('١'), findsOneWidget);
  });

  testWidgets('التهنئة عند إتمام التصنيف فقط، ويبقى على الذكر', (tester) async {
    await openPair(tester, {});
    // إيقاف الانتقال التلقائي للبقاء على نفس الذكر.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // إتمام الذكر الأول وحده: بلا تهنئة، ويبقى عليه.
    await tap(tester, 'احسب تكرارًا');
    await tap(tester, 'احسب تكرارًا');
    await tester.pump(DhikrCounterScreen.advanceDelay);
    expect(find.text('أحسنت وبارك الله فيك'), findsNothing);
    expect(ring('٠'), findsOneWidget);
    expect(find.text('نص أول'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // إتمام الذكر الثاني بالانتقال اليدوي يكمل التصنيف فتظهر التهنئة.
    await tester.fling(find.text('نص أول'), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('نص ثان'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'احسب تكرارًا');
    }
    await tester.pump();
    expect(find.text('أحسنت وبارك الله فيك'), findsOneWidget);
  });

  testWidgets('السحب لليمين: التالي يدخل من اليسار والحالي يخرج يمينًا', (
    tester,
  ) async {
    await openPair(tester, {});
    final middle = tester.getCenter(find.text('نص أول')).dx;
    await tester.fling(find.text('نص أول'), const Offset(200, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(find.text('نص ثان')).dx, lessThan(middle));
    expect(tester.getCenter(find.text('نص أول')).dx, greaterThan(middle));
    await tester.pumpAndSettle();
  });

  testWidgets('السحب لليسار: السابق يدخل من اليمين ويخرج الحالي يسارًا', (
    tester,
  ) async {
    await openPair(tester, {});
    final middle = tester.getCenter(find.text('نص أول')).dx;
    await tester.fling(find.text('نص أول'), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    await tester.fling(find.text('نص ثان'), const Offset(-200, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(find.text('نص أول')).dx, greaterThan(middle));
    expect(tester.getCenter(find.text('نص ثان')).dx, lessThan(middle));
    await tester.pumpAndSettle();
  });

  testWidgets('الانتقال التلقائي: يدخل من اليسار ويخرج الحالي يمينًا', (
    tester,
  ) async {
    await openPair(tester, {});
    final middle = tester.getCenter(find.text('نص أول')).dx;
    await tap(tester, 'احسب تكرارًا');
    await tap(tester, 'احسب تكرارًا');
    await tester.pump(DhikrCounterScreen.advanceDelay);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(find.text('نص ثان')).dx, lessThan(middle));
    expect(tester.getCenter(find.text('نص أول')).dx, greaterThan(middle));
    await tester.pumpAndSettle();
  });

  testWidgets('إكمال آخر ذكر يرجع للبداية ولو تُخطّي غيره', (tester) async {
    final state = await openPair(tester, {});
    await tester.fling(find.text('نص أول'), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'احسب تكرارًا');
    }
    await tester.pump(DhikrCounterScreen.advanceDelay);

    await show(
      tester,
      DhikrCounterScreen(
        key: UniqueKey(),
        repository: pair,
        state: state,
        categoryId: 'morning',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('نص أول'), findsOneWidget);
  });

  testWidgets('الإكمال يبقى ظاهرًا بعد مهلة الانتقال عندما يكون الانتقال التلقائي مغلقًا', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final state = AzkarState(prefs);
    addTearDown(state.dispose);
    const repository = _Repository([
      Dhikr(id: 'a', text: 'نص أول', target: 2),
      Dhikr(id: 'b', text: 'نص ثان', target: 2),
    ]);
    await show(
      tester,
      DhikrCounterScreen(
        categoryId: 'c',
        repository: repository,
        state: state,
      ),
    );
    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    await tester.tap(ring('٠'));
    await tester.pump();
    await tester.tap(ring('١'));
    await tester.pump();
    expect(find.text('اكتمل'), findsOneWidget);

    // بعد انقضاء مهلة الانتقال: لا يعود زر العدّ ولا يزيد العدد.
    await tester.pump(DhikrCounterScreen.advanceDelay);
    await tester.pumpAndSettle();
    expect(find.text('اكتمل'), findsOneWidget);
    expect(find.text('احسب تكرارًا'), findsNothing);
    expect(state.isDone('c', 'a'), isTrue);
  });

  testWidgets('الانتقال التلقائي ينقل إلى الذكر التالي عند الإكمال', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final state = AzkarState(prefs);
    addTearDown(state.dispose);
    const repository = _Repository([
      Dhikr(id: 'a', text: 'نص أول', target: 2),
      Dhikr(id: 'b', text: 'نص ثان', target: 2),
    ]);
    await show(
      tester,
      DhikrCounterScreen(
        categoryId: 'c',
        repository: repository,
        state: state,
      ),
    );
    await tester.tap(ring('٠'));
    await tester.pump();
    await tester.tap(ring('١'));
    await tester.pump();
    await tester.pump(DhikrCounterScreen.advanceDelay);
    await tester.pumpAndSettle();
    expect(find.textContaining('الذكر ٢ من ٢'), findsWidgets);
    expect(find.text('نص ثان'), findsWidgets);
  });
}
