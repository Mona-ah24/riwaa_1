import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/audio_repository.dart';
import '../domain/reciter.dart';
import 'bundled_reciters.dart';

/// مصدر التلاوات: Quran.com API v4.
class QuranAudioApi implements AudioRepository {
  QuranAudioApi({http.Client? client, this.base = defaultBase})
    : _client = client ?? http.Client();

  static const defaultBase = 'https://api.quran.com/api/v4';
  static const versesBase = 'https://verses.quran.com/';
  static const _timeout = Duration(seconds: 20);

  final http.Client _client;
  final String base;

  @override
  Future<List<Reciter>> reciters() async {
    final json = await _get('$base/resources/recitations?language=ar');
    return parseReciters(json);
  }

  @override
  Future<SurahAudio> surahAudio(int reciterId, int surah) async {
    final json = await _get('$base/chapter_recitations/$reciterId/$surah');
    return parseSurahAudio(json);
  }

  @override
  Future<AyahStarts?> ayahStarts(int reciterId, int surah) async {
    final json = await _get(
      '$base/chapter_recitations/$reciterId/$surah?segments=true',
    );
    return parseAyahStarts(json);
  }

  Future<Object?> _get(String url) async {
    final http.Response response;
    try {
      response = await _client.get(Uri.parse(url)).timeout(_timeout);
    } on Exception {
      throw const AudioException('تعذّر الاتصال بمصدر التلاوات');
    }
    if (response.statusCode != 200) {
      throw AudioException('المصدر رد بحالة ${response.statusCode}');
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AudioException('رد غير مفهوم من المصدر');
    }
  }

  /// تحليل رد قائمة القراء، مع الرجوع للمدمجة عند أي خلل.
  static List<Reciter> parseReciters(Object? json) {
    final rows = switch (json) {
      {'recitations': final List<dynamic> rows} => rows,
      _ => null,
    };
    if (rows == null) return bundledReciters;
    final parsed = <Reciter>[];
    for (final row in rows) {
      if (row is! Map) continue;
      final id = row['id'];
      final name = switch (row['translated_name']) {
        {'name': final String name} when name.trim().isNotEmpty => name.trim(),
        _ => row['reciter_name'] is String
            ? (row['reciter_name'] as String).trim()
            : '',
      };
      if (id is! int || name.isEmpty) continue;
      parsed.add(Reciter(id: id, name: name, style: row['style'] as String?));
    }
    // نعرض المدمجة أولًا وبأسمائها العربية المعتمدة، ثم بقية المصدر.
    final known = {for (final r in bundledReciters) r.id};
    return [
      for (final r in bundledReciters)
        parsed.firstWhere((p) => p.id == r.id, orElse: () => r),
      for (final r in parsed)
        if (!known.contains(r.id)) r,
    ];
  }

  static SurahAudio parseSurahAudio(Object? json) {
    final file = switch (json) {
      {'audio_file': final Map<String, dynamic> file} => file,
      _ => null,
    };
    final url = file?['audio_url'];
    if (url is! String || url.isEmpty) {
      throw const AudioException('لا يوجد ملف صوتي لهذه السورة');
    }
    final size = file?['file_size'];
    return SurahAudio(
      Uri.parse(url.startsWith('http') ? url : '$versesBase$url'),
      fileSize: size is num ? size.toInt() : null,
    );
  }

  /// يعيد null إذا لم يرجع المصدر توقيتات، فيُخفى خيار «استمعي من هنا».
  static AyahStarts? parseAyahStarts(Object? json) {
    final file = switch (json) {
      {'audio_file': final Map<String, dynamic> file} => file,
      _ => null,
    };
    final timestamps = file?['timestamps'];
    if (timestamps is! List) return null;
    final starts = <int, int>{};
    for (final row in timestamps) {
      if (row is! Map) continue;
      final from = row['timestamp_from'];
      final ayah = _ayahOf(row['verse_key']);
      if (ayah != null && from is num) starts[ayah] = from.toInt();
    }
    return starts.isEmpty ? null : starts;
  }

  static int? _ayahOf(Object? verseKey) {
    if (verseKey is! String) return null;
    final parts = verseKey.split(':');
    if (parts.length != 2) return null;
    return int.tryParse(parts[1]);
  }
}
