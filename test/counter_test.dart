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

    await tap(tester, 'تسبيح');
    expect(session.count, 2);
  });

  testWidgets('العدّ يقف عند الهدف وينتقل مرة واحدة ويُحفَظ', (tester) async {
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
    expect(find.text('نص ثان'), findsOneWidget);
    await tester.pump(DhikrCounterScreen.advanceDelay * 2);
    expect(find.text('نص ثان'), findsOneWidget);
    expect(state.count('morning/b'), 0);

    await tap(tester, 'السابق');
    expect(ring('٢'), findsOneWidget);
    await tester.pump(DhikrCounterScreen.advanceDelay * 2);
    expect(find.text('نص أول'), findsOneWidget);

    final restored = AzkarState(prefs);
    addTearDown(restored.dispose);
    expect(restored.count('morning/a'), 2);
    expect(restored.count('evening/a'), 0);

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
    expect(find.text('احسبي تكرارًا'), findsNothing);
    expect(find.text('تصفير العداد'), findsNothing);
    expect(state.count('wake/a'), 0);
  });
}
