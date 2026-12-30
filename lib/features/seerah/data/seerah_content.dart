import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/seerah.dart';

/// محتوى السيرة كما يقرأ من assets/seerah/seerah.json.
class SeerahContent {
  const SeerahContent({
    required this.version,
    required this.categories,
    required this.sources,
    required this.referenceCategories,
    this.primarySourceId,
    this.contentNote,
  });

  static const asset = 'assets/seerah/seerah.json';

  final String version;
  final List<SeerahCategory> categories;
  final List<SeerahSource> sources;
  final List<SeerahReferenceCategory> referenceCategories;
  final String? primarySourceId;
  final String? contentNote;

  SeerahSource? get primarySource =>
      sources.where((s) => s.id == primarySourceId).firstOrNull;

  static Future<SeerahContent> load(AssetBundle bundle) async =>
      parse(await bundle.loadString(asset));

  /// التحقق من سلامة الملف: كل حدث له تصنيف ومرجع واحد على الأقل.
  static SeerahContent parse(String raw) {
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('ملف السيرة ليس كائنًا');
    }
    final version = data['version'];
    if (version is! String || version.isEmpty) {
      throw const FormatException('ملف السيرة بلا إصدار');
    }
    final sources = <String, SeerahSource>{};
    for (final row in _list(data['sources'])) {
      final id = _string(row['id']);
      final title = _string(row['title']);
      if (id == null || title == null) {
        throw const FormatException('مرجع بلا معرّف أو عنوان');
      }
      sources[id] = SeerahSource(
        id: id,
        title: title,
        author: _string(row['author']),
        kind: _string(row['kind']),
      );
    }
    final categories = <SeerahCategory>[];
    final seen = <String>{};
    for (final row in _list(data['categories'])) {
      final id = _string(row['id']);
      final title = _string(row['title']);
      if (id == null || title == null || !seen.add(id)) {
        throw const FormatException('تصنيف بلا معرّف أو مكرر');
      }
      final events = <SeerahEvent>[];
      for (final eventRow in _list(row['events'])) {
        final eventId = _string(eventRow['id']);
        final eventTitle = _string(eventRow['title']);
        final body = _string(eventRow['body']);
        if (eventId == null || eventTitle == null || body == null) {
          throw FormatException('حدث ناقص في $id');
        }
        final refs = <SeerahSourceRef>[];
        for (final refRow in _list(eventRow['sources'])) {
          final sourceId = _string(refRow['sourceId']);
          final source = sources[sourceId];
          if (source == null) {
            throw FormatException('الحدث $eventId يشير لمرجع غير معروف');
          }
          refs.add(
            SeerahSourceRef(
              sourceId: source.id,
              title: source.title,
              author: source.author,
              detail: _string(refRow['detail']),
            ),
          );
        }
        // ضابط المحتوى: لا حدث بلا مصدر.
        if (refs.isEmpty) {
          throw FormatException('الحدث $eventId بلا مرجع');
        }
        events.add(
          SeerahEvent(
            id: eventId,
            categoryId: id,
            title: eventTitle,
            body: body,
            lessons: [
              for (final lesson in _strings(eventRow['lessons'])) lesson,
            ],
            place: _string(eventRow['place']),
            dateLabel: _string(eventRow['dateLabel']),
            draft: eventRow['draft'] == true,
            sources: refs,
          ),
        );
      }
      categories.add(
        SeerahCategory(
          id: id,
          title: title,
          summary: _string(row['summary']),
          era: _string(row['era']),
          events: events,
        ),
      );
    }
    final referenceCategories = <SeerahReferenceCategory>[];
    for (final row in _list(data['referenceCategories'])) {
      final id = _string(row['id']);
      final title = _string(row['title']);
      if (id == null || title == null) {
        throw const FormatException('تصنيف مراجع ناقص');
      }
      referenceCategories.add(
        SeerahReferenceCategory(id: id, title: title),
      );
    }
    final books = <String, List<SeerahBook>>{};
    for (final row in _list(data['referenceBooks'])) {
      final id = _string(row['id']);
      final categoryId = _string(row['categoryId']);
      final title = _string(row['title']);
      if (id == null || categoryId == null || title == null) {
        throw const FormatException('كتاب مرجعي ناقص');
      }
      books.putIfAbsent(categoryId, () => []).add(
        SeerahBook(
          id: id,
          categoryId: categoryId,
          title: title,
          author: _string(row['author']),
          note: _string(row['note']),
          url: _string(row['url']),
        ),
      );
    }
    return SeerahContent(
      version: version,
      categories: categories,
      sources: sources.values.toList(),
      referenceCategories: [
        for (final category in referenceCategories)
          SeerahReferenceCategory(
            id: category.id,
            title: category.title,
            books: books[category.id] ?? const [],
          ),
      ],
      primarySourceId: _string(data['primarySourceId']),
      contentNote: _string(data['contentNote']),
    );
  }

  static List<Map<String, dynamic>> _list(Object? value) => [
    for (final row in value is List ? value : const [])
      if (row is Map<String, dynamic>) row,
  ];

  static List<String> _strings(Object? value) => [
    for (final row in value is List ? value : const []) ?_string(row),
  ];

  static String? _string(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
