import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/text_search.dart';
import '../domain/seerah.dart';
import '../domain/seerah_repository.dart';
import 'seerah_content.dart';

/// يقرأ المحتوى من قاعدة البيانات بعد تحميله من الملف مرة واحدة لكل إصدار.
class DriftSeerahRepository implements SeerahRepository {
  DriftSeerahRepository(this._db);

  final AppDatabase _db;

  /// يحمّل الملف إلى قاعدة البيانات عند أول تشغيل أو عند تغيّر الإصدار.
  Future<void> ensureLoaded(SeerahContent content) async {
    if (await version() == content.version) return;
    await _db.transaction(() async {
      await _db.delete(_db.seerahEventSources).go();
      await _db.delete(_db.seerahEvents).go();
      await _db.delete(_db.seerahSources).go();
      await _db.delete(_db.seerahCategories).go();
      await _db.delete(_db.referenceBooks).go();
      await _db.delete(_db.referenceCategories).go();
      // إدخالات متتابعة داخل معاملة واحدة: أبطأ من batch لكنها مضمونة
      // الترتيب والاكتمال قبل إغلاق المعاملة.
      for (final source in content.sources) {
        await _db
            .into(_db.seerahSources)
            .insert(
              SeerahSourcesCompanion.insert(
                id: source.id,
                title: source.title,
                author: Value(source.author),
                kind: Value(source.kind),
              ),
            );
      }
      for (var index = 0; index < content.categories.length; index++) {
        final category = content.categories[index];
        await _db
            .into(_db.seerahCategories)
            .insert(
              SeerahCategoriesCompanion.insert(
                id: category.id,
                title: category.title,
                summary: Value(category.summary),
                era: Value(category.era),
                position: Value(index),
              ),
            );
        for (var e = 0; e < category.events.length; e++) {
          final event = category.events[e];
          await _db
              .into(_db.seerahEvents)
              .insert(
                SeerahEventsCompanion.insert(
                  id: event.id,
                  categoryId: category.id,
                  title: event.title,
                  body: event.body,
                  lessons: Value(
                    event.lessons.isEmpty ? null : event.lessons.join('\n'),
                  ),
                  place: Value(event.place),
                  dateLabel: Value(event.dateLabel),
                  draft: Value(event.draft),
                  position: Value(e),
                ),
              );
          for (final ref in event.sources) {
            await _db
                .into(_db.seerahEventSources)
                .insert(
                  SeerahEventSourcesCompanion.insert(
                    eventId: event.id,
                    sourceId: ref.sourceId,
                    detail: Value(ref.detail),
                  ),
                );
          }
        }
      }
      for (var i = 0; i < content.referenceCategories.length; i++) {
        final category = content.referenceCategories[i];
        await _db
            .into(_db.referenceCategories)
            .insert(
              ReferenceCategoriesCompanion.insert(
                id: category.id,
                title: category.title,
                position: Value(i),
              ),
            );
        for (var b = 0; b < category.books.length; b++) {
          final book = category.books[b];
          await _db
              .into(_db.referenceBooks)
              .insert(
                ReferenceBooksCompanion.insert(
                  id: book.id,
                  categoryId: book.categoryId,
                  title: book.title,
                  author: Value(book.author),
                  note: Value(book.note),
                  url: Value(book.url),
                  position: Value(b),
                ),
              );
        }
      }
      await _db
          .update(_db.settingsRows)
          .write(SettingsRowsCompanion(seerahVersion: Value(content.version)));
    });
  }

  @override
  Future<String> version() async {
    final row = await _db.select(_db.settingsRows).getSingle();
    return row.seerahVersion;
  }

  @override
  Future<List<SeerahCategory>> categories() async {
    final rows =
        await (_db.select(_db.seerahCategories)
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final events = await _allEvents();
    return [
      for (final row in rows)
        SeerahCategory(
          id: row.id,
          title: row.title,
          summary: row.summary,
          era: row.era,
          events: [
            for (final event in events)
              if (event.categoryId == row.id) event,
          ],
        ),
    ];
  }

  @override
  Future<SeerahCategory?> category(String id) async =>
      (await categories()).where((c) => c.id == id).firstOrNull;

  Future<List<SeerahEvent>> _allEvents() async {
    final rows =
        await (_db.select(_db.seerahEvents)
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final refs =
        await (_db.select(_db.seerahEventSources)
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    final sources = {
      for (final row in await _db.select(_db.seerahSources).get()) row.id: row,
    };
    return [
      for (final row in rows)
        SeerahEvent(
          id: row.id,
          categoryId: row.categoryId,
          title: row.title,
          body: row.body,
          lessons: row.lessons == null
              ? const []
              : row.lessons!.split('\n').where((l) => l.trim().isNotEmpty).toList(),
          place: row.place,
          dateLabel: row.dateLabel,
          draft: row.draft,
          sources: [
            for (final ref in refs)
              if (ref.eventId == row.id)
                SeerahSourceRef(
                  sourceId: ref.sourceId,
                  title: sources[ref.sourceId]?.title ?? ref.sourceId,
                  author: sources[ref.sourceId]?.author,
                  detail: ref.detail,
                ),
          ],
        ),
    ];
  }

  @override
  Future<SeerahEvent?> event(String id) async =>
      (await _allEvents()).where((e) => e.id == id).firstOrNull;

  @override
  Future<SeerahResults> search(String query) async {
    final needle = searchKey(query);
    if (needle.isEmpty) return const SeerahResults();
    final categories = await this.categories();
    final events = await _allEvents();
    return SeerahResults(
      categories: [
        for (final category in categories)
          if (searchKey(category.title).contains(needle)) category,
      ],
      events: [
        for (final event in events)
          if (searchKey(event.title).contains(needle)) event,
      ],
    );
  }

  @override
  Future<List<SeerahReferenceCategory>> library() async {
    final categories =
        await (_db.select(_db.referenceCategories)
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final books =
        await (_db.select(_db.referenceBooks)
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return [
      for (final category in categories)
        SeerahReferenceCategory(
          id: category.id,
          title: category.title,
          books: [
            for (final book in books)
              if (book.categoryId == category.id)
                SeerahBook(
                  id: book.id,
                  categoryId: book.categoryId,
                  title: book.title,
                  author: book.author,
                  note: book.note,
                  url: book.url,
                ),
          ],
        ),
    ];
  }

  @override
  Future<SeerahBook?> book(String id) async {
    for (final category in await library()) {
      for (final book in category.books) {
        if (book.id == id) return book;
      }
    }
    return null;
  }
}
