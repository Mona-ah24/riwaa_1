import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// سلامة محتوى الأذكار: كل باب له نص ومرجع، ولا نص فارغ.
void main() {
  final categories =
      jsonDecode(File('assets/azkar/categories.json').readAsStringSync())
          as List<dynamic>;
  final data =
      jsonDecode(File('assets/azkar/azkar.json').readAsStringSync())
          as Map<String, dynamic>;

  test('كل الأبواب موجودة ولها أذكار', () {
    expect(categories.length, greaterThanOrEqualTo(100));
    for (final raw in categories) {
      final category = raw as Map<String, dynamic>;
      final items = data[category['id']] as List<dynamic>?;
      expect(items, isNotNull, reason: '${category['id']}');
      expect(items!, isNotEmpty, reason: '${category['id']}');
      expect(items.length, category['count'], reason: '${category['id']}');
      expect((category['title'] as String).trim(), isNotEmpty);
    }
  });

  test('كل ذكر له نص ومرجع، والهدف رقم موجب', () {
    for (final entry in data.entries) {
      for (final raw in entry.value as List<dynamic>) {
        final item = raw as Map<String, dynamic>;
        expect((item['text'] as String).trim(), isNotEmpty, reason: item['id'] as String);
        expect((item['reference'] as String).trim(), isNotEmpty,
            reason: item['id'] as String);
        expect(item['target'] as int, greaterThan(0), reason: item['id'] as String);
      }
    }
  });

  test('أذكار بعد الصلاة كاملة كما في حصن المسلم', () {
    final after = categories.cast<Map<String, dynamic>>().firstWhere(
          (c) => (c['title'] as String).contains('بعد السلام'),
        );
    final items = (data[after['id']] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(items.length, 10);
    expect(
      items.any((x) => (x['text'] as String).contains('أستغفر الله')),
      isTrue,
    );
    expect(items.any((x) => (x['text'] as String).contains('آيَةَ الْكُرْسِيّ')
        || (x['text'] as String).contains('الْحَيُّ الْقَيُّومُ')), isTrue);
    expect(items.any((x) => x['target'] == 33), isTrue);
    expect(items.any((x) => x['target'] == 10), isTrue);
    // المعوذات مفصولة: ثلاث سور مستقلة كل واحدة ثلاث مرات.
    String bare(String value) =>
        value.replaceAll(RegExp('[\u064B-\u0652\u0640]'), '');
    final muawwidhat = items
        .where(
          (x) => bare(x['text'] as String).contains('قل هو الله أحد'),
        )
        .toList();
    final falaq = items
        .where(
          (x) => bare(x['text'] as String).contains('قل أعوذ برب الفلق'),
        )
        .toList();
    final nas = items
        .where(
          (x) => bare(x['text'] as String).contains('قل أعوذ برب الناس'),
        )
        .toList();
    expect(falaq.length, 1);
    expect(nas.length, 1);
    expect(muawwidhat.length, 1);
    for (final item in [...muawwidhat, ...falaq, ...nas]) {
      expect(item['target'], 3);
    }
  });
}
