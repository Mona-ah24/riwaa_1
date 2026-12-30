import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/core/database/app_database.dart';
import 'package:riwaa_app/features/seerah/data/drift_seerah_repository.dart';
import 'package:riwaa_app/features/seerah/data/seerah_content.dart';

String asset() => File('assets/seerah/seerah.json').readAsStringSync();

void main() {
  test('ملف المحتوى صالح، وكل حدث له مرجع واحد على الأقل', () {
    final content = SeerahContent.parse(asset());
    expect(content.version, isNotEmpty);
    expect(content.categories, isNotEmpty);
    final events = [
      for (final category in content.categories) ...category.events,
    ];
    expect(events, isNotEmpty);
    for (final event in events) {
      expect(event.sources, isNotEmpty, reason: event.id);
      expect(event.sources.first.title.trim(), isNotEmpty);
      expect(event.title.trim(), isNotEmpty);
      expect(event.body.trim(), isNotEmpty);
    }
    expect(content.primarySource, isNotNull);
    expect(content.referenceCategories, isNotEmpty);
  });

  test('كل المراحل الست فيها أحداث مكتوبة كاملة بلا نصوص مؤقتة', () {
    final content = SeerahContent.parse(asset());
    expect(content.categories.length, 6);
    for (final category in content.categories) {
      expect(category.events, isNotEmpty, reason: category.id);
      for (final event in category.events) {
        expect(event.draft, isFalse, reason: event.id);
        // النص الكامل لا يكون سطرًا مختصرًا: نقيس الطول لضمان نص وافٍ.
        expect(event.body.length, greaterThan(600), reason: event.id);
        expect(event.lessons.length, greaterThanOrEqualTo(2), reason: event.id);
        expect(event.sources.length, greaterThanOrEqualTo(2), reason: event.id);
        expect(event.dateLabel, isNotNull, reason: event.id);
      }
    }
    final events = [
      for (final category in content.categories) ...category.events,
    ];
    expect(events.length, greaterThanOrEqualTo(23));
  });

  test('حدث بلا مرجع يوقف التحميل', () {
    final data = jsonDecode(asset()) as Map<String, dynamic>;
    final categories = data['categories'] as List<dynamic>;
    final first = categories.first as Map<String, dynamic>;
    final events = first['events'] as List<dynamic>;
    (events.first as Map<String, dynamic>)['sources'] = <dynamic>[];
    expect(
      () => SeerahContent.parse(jsonEncode(data)),
      throwsA(isA<FormatException>()),
    );
  });

  test('مرجع غير معروف يوقف التحميل', () {
    final data = jsonDecode(asset()) as Map<String, dynamic>;
    final categories = data['categories'] as List<dynamic>;
    final events =
        (categories.first as Map<String, dynamic>)['events'] as List<dynamic>;
    ((events.first as Map<String, dynamic>)['sources'] as List<dynamic>).first =
        {'sourceId': 'missing', 'detail': 'بلا مصدر'};
    expect(
      () => SeerahContent.parse(jsonEncode(data)),
      throwsA(isA<FormatException>()),
    );
  });

  test('يُحمّل إلى Drift مرة واحدة لكل إصدار، ويبحث بالعناوين فقط', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repository = DriftSeerahRepository(db);
    final content = SeerahContent.parse(asset());
    await repository.ensureLoaded(content);
    expect(await repository.version(), content.version);

    final categories = await repository.categories();
    expect(categories.length, content.categories.length);
    final events = [
      for (final category in categories) ...category.events,
    ];
    expect(events.length, 26);
    final badr = events.firstWhere((e) => e.title.contains('بدر'));
    expect(badr.sources.length, greaterThan(1));
    expect(badr.draft, isFalse);
    expect(badr.lessons, isNotEmpty);

    final byTitle = await repository.search('بدر');
    expect(byTitle.events, isNotEmpty);
    // البحث لا يدخل في النصوص: كلمة من متن الحدث فقط لا تُرجع نتيجة.
    final inBody = await repository.search('الفرقان');
    expect(inBody.events, isEmpty);

    final library = await repository.library();
    expect(library, isNotEmpty);
    expect(library.first.books, isNotEmpty);
    final book = await repository.book('raheeq');
    expect(book?.author, contains('المباركفوري'));
  });
}
