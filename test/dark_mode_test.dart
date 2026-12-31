import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/app/theme/app_theme.dart';
import 'package:riwaa_app/core/theme/riwaa_theme.dart';
import 'package:riwaa_app/core/widgets/riwaa_widgets.dart';

/// تباين الوضع الداكن: النص والعناصر داخل البطاقات يجب أن تكون مرئية،
/// ولا نستخدم خلفيات بيضاء ثابتة مع نص فاتح.
void main() {
  testWidgets('الوضع الداكن: نص البطاقات والأزرار مرئي', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                Panel(
                  child: Column(
                    children: [
                      Text('نص عادي', style: TextStyle(color: context.ink)),
                      const Muted('نص خافت'),
                    ],
                  ),
                ),
                ChoiceStrip(
                  labels: const ['اليوم', 'الأسبوع'],
                  index: 1,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final theme = Theme.of(tester.element(find.text('نص عادي')));
    expect(theme.brightness, Brightness.dark);
    // النص العادي يجب أن يكون فاتحًا على خلفية داكنة.
    final ink = tester.widget<Text>(find.text('نص عادي')).style!.color!;
    expect(ink.computeLuminance(), greaterThan(0.5));
    final muted = tester.widget<Text>(find.text('نص خافت')).style!.color!;
    expect(muted.computeLuminance(), greaterThan(0.2));
    // خلفية العنصر المحدد ليست بيضاء ثابتة في الداكن.
    final button = tester.widget<TextButton>(
      find.ancestor(
        of: find.text('الأسبوع'),
        matching: find.byType(TextButton),
      ),
    );
    final bg = button.style!.backgroundColor!.resolve({});
    expect(bg, isNot(Colors.white));
  });
}
