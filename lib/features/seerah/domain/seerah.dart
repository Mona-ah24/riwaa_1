class SeerahSource {
  const SeerahSource({
    required this.id,
    required this.title,
    this.author,
    this.kind,
  });

  final String id;
  final String title;
  final String? author;
  final String? kind;
}

/// مرجع مرتبط بحدث، مع تفاصيل الموضع في الكتاب.
class SeerahSourceRef {
  const SeerahSourceRef({
    required this.sourceId,
    required this.title,
    this.author,
    this.detail,
  });

  final String sourceId;
  final String title;
  final String? author;
  final String? detail;
}

class SeerahEvent {
  const SeerahEvent({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.body,
    this.lessons = const [],
    this.place,
    this.dateLabel,
    this.draft = false,
    this.sources = const [],
  });

  final String id;
  final String categoryId;
  final String title;
  final String body;
  final List<String> lessons;
  final String? place;
  final String? dateLabel;

  /// نص مؤقت ينتظر المراجعة من المصدر المعتمد.
  final bool draft;
  final List<SeerahSourceRef> sources;
}

class SeerahCategory {
  const SeerahCategory({
    required this.id,
    required this.title,
    this.summary,
    this.era,
    this.events = const [],
  });

  final String id;
  final String title;
  final String? summary;
  final String? era;
  final List<SeerahEvent> events;
}

class SeerahBook {
  const SeerahBook({
    required this.id,
    required this.categoryId,
    required this.title,
    this.author,
    this.note,
    this.url,
  });

  final String id;
  final String categoryId;
  final String title;
  final String? author;
  final String? note;
  final String? url;
}

class SeerahReferenceCategory {
  const SeerahReferenceCategory({
    required this.id,
    required this.title,
    this.books = const [],
  });

  final String id;
  final String title;
  final List<SeerahBook> books;
}

/// بحث بالعناوين فقط، لا داخل النصوص الكاملة.
class SeerahResults {
  const SeerahResults({this.categories = const [], this.events = const []});
  final List<SeerahCategory> categories;
  final List<SeerahEvent> events;
  bool get isEmpty => categories.isEmpty && events.isEmpty;
}
