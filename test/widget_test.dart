import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/app/app.dart';
import 'package:riwaa_app/features/settings/domain/entities/app_settings.dart';
import 'package:riwaa_app/features/settings/domain/repositories/settings_repository.dart';

class _FakeRepository implements SettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings();

  @override
  Future<void> saveReminders(bool enabled) async {}

  @override
  Future<void> saveTheme(AppThemePreference theme) async {}
}

void main() {
  testWidgets('تفتح بالعربي وRTL ويتغير الثيم', (tester) async {
    await tester.pumpWidget(
      RiwaaApp(repository: _FakeRepository(), initial: const AppSettings()),
    );
    await tester.pumpAndSettle();
    final home = tester.element(find.text('الصلاة القادمة'));
    expect(Directionality.of(home), TextDirection.rtl);

    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    final page = tester.element(find.text('مظهر التطبيق'));
    expect(Theme.of(page).brightness, Brightness.dark);
  });
}
