import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/azkar/presentation/azkar_screens.dart';
import 'package:riwaa_app/features/azkar/presentation/azkar_state.dart';
import 'package:riwaa_app/features/azkar/presentation/personal_azkar_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features_widget_test.dart' show open, start;

Future<void> fill(WidgetTester tester, String label, String value) async {
  await tester.enterText(find.widgetWithText(TextFormField, label), value);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('الإضافة والتعديل والحذف تبقى بعد إعادة التحميل', () async {
    final prefs = await SharedPreferences.getInstance();
    AzkarState reload() {
      final state = AzkarState(prefs);
      addTearDown(state.dispose);
      return state;
    }

    final state = reload();
    expect(state.add(text: '  ', repeatCount: 3), isFalse);
    expect(state.add(text: 'نص', repeatCount: 0), isFalse);
    expect(state.add(text: 'نص', repeatCount: -1), isFalse);
    expect(state.add(text: 'نص', repeatCount: 3, description: 'ملاحظة'), isTrue);

    final added = reload().personal.single;
    expect(added.text, 'نص');
    expect(added.repeatCount, 3);
    expect(added.description, 'ملاحظة');

    expect(state.update(added.id, text: 'معدل', repeatCount: 5), isTrue);
    expect(reload().personal.single.text, 'معدل');
    expect(reload().personal.single.repeatCount, 5);

    state.favorite(added.id);
    state.increment('personal/${added.id}', 5);
    state.delete(added.id);
    final after = reload();
    expect(after.personal, isEmpty);
    expect(after.saved(added.id), isFalse);
    expect(after.count('personal/${added.id}'), 0);
  });

  test('النصوص القديمة لا تضيع ولا يُخترع لها عدد', () async {
    SharedPreferences.setMockInitialValues({
      'azkar.personal': ['نص قديم'],
    });
    final state = AzkarState(await SharedPreferences.getInstance());
    addTearDown(state.dispose);
    expect(state.personal.single.text, 'نص قديم');
    expect(state.personal.single.repeatCount, isNull);
  });

  test('عدد التكرار يقبل الأرقام العربية', () {
    expect(parseRepeatCount('٣٣'), 33);
    expect(parseRepeatCount('۱۲'), 12);
    expect(parseRepeatCount('10'), 10);
    expect(parseRepeatCount('1.5'), isNull);
  });

  testWidgets('صفحة أذكاري الشخصية: تحقق وإضافة وعدّ', (tester) async {
    await start(tester);
    await open(tester, 'الأذكار');
    await open(tester, 'أذكاري الشخصية');
    expect(find.byType(PersonalAzkarScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await open(tester, 'إضافة ذكر');
    await fill(tester, 'عدد التكرار', '0');
    await open(tester, 'حفظ');
    expect(find.text('اكتبي نص الذكر'), findsOneWidget);
    expect(find.text('أدخلي عددًا صحيحًا أكبر من صفر'), findsOneWidget);

    await fill(tester, 'نص الذكر', 'ذكر تجريبي');
    await fill(tester, 'عدد التكرار', '٢');
    await open(tester, 'حفظ');
    expect(find.text('التكرار: ٢'), findsOneWidget);

    await open(tester, 'ذكر تجريبي');
    expect(find.byType(DhikrCounterScreen), findsOneWidget);
    await open(tester, 'ذكر تجريبي');
    // دون pumpAndSettle حتى لا تنقضي مهلة التصفير.
    await tester.tap(find.text('ذكر تجريبي').last);
    await tester.pump();
    expect(find.text('اكتمل'), findsOneWidget);
    await tester.pump(DhikrCounterScreen.advanceDelay);
  });
}
