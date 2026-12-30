import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/text_search.dart';
import '../domain/qcf_layout.dart';
import '../domain/quran_repository.dart';
import 'qcf_loader.dart';

class TanzilRepository implements QuranRepository {
  TanzilRepository._(this._ayahs, this._names, this._parts, this.printed);

  @override
  final QcfLayout? printed;

  static const attribution = 'Tanzil Project · Uthmani v1.1 · CC BY 3.0';
  static const download = 'https://tanzil.net/download/';
  static const _prefix = ['s', 'j', 'h', 'p'];
  static const _label = ['سورة', 'الجزء', 'الحزب', 'صفحة'];

  final List<QuranAyah> _ayahs;
  final List<String> _names;
  final List<List<int>> _parts;
  late final _searchKeys = _ayahs.map((a) => searchKey(a.verse)).toList();

  static Future<TanzilRepository> load(AssetBundle bundle) async => fromText(
    await bundle.loadString('assets/quran/quran-uthmani.txt'),
    await bundle.loadString('assets/quran/index.json'),
    printed: await loadQcfLayout(bundle),
  );

  static TanzilRepository fromText(
    String text,
    String metadata, {
    QcfLayout? printed,
  }) {
    final data = jsonDecode(metadata) as Map<String, dynamic>;
    final surahs = (data['surahs'] as List).cast<List<dynamic>>();
    final ayahs = <QuranAyah>[];
    for (final line in const LineSplitter().convert(text)) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final cols = line.split('|');
      if (cols.length != 3 || cols[2].isEmpty) {
        throw const FormatException('Invalid Tanzil ayah row');
      }
      final surah = int.parse(cols[0]);
      final number = int.parse(cols[1]);
      final verse = cols[2];
      var openingLength = 0;
      if (surah > 1 && surah != 9 && number == 1) {
        // Tanzil prefixes unnumbered basmalas to the first ayah in this
        // download format. Split only for layout, keeping the source intact.
        final opening = verse.split(' ').take(4).join(' ');
        if (verse.length <= opening.length ||
            searchKey(opening) != searchKey(ayahs.first.text)) {
          throw const FormatException('Missing Tanzil opening');
        }
        openingLength = opening.length;
      }
      ayahs.add(
        QuranAyah(
          surah,
          number,
          verse,
          ayahs.length,
          openingLength: openingLength,
        ),
      );
    }
    if (ayahs.length != 6236 || surahs.length != 114) {
      throw const FormatException('Invalid Quran length');
    }
    var offset = 0;
    for (var i = 0; i < surahs.length; i++) {
      final s = surahs[i];
      if (s[0] != offset || s[1] is! int || (s[1] as int) < 1) {
        throw const FormatException('Invalid surah boundary');
      }
      for (var a = 1; a <= (s[1] as int); a++, offset++) {
        if (offset >= ayahs.length ||
            ayahs[offset].surah != i + 1 ||
            ayahs[offset].number != a) {
          throw const FormatException('Invalid ayah sequence');
        }
      }
    }
    if (offset != ayahs.length) throw const FormatException('Unindexed ayahs');
    final parts = <List<int>>[
      surahs.map((s) => s[0] as int).toList(),
      for (final key in ['juz', 'hizb', 'pages'])
        (data[key] as List).cast<int>(),
    ];
    // صفحات الطبعة المضمّنة تحل محل التقسيم القديم في كل الانتقالات.
    if (printed != null) {
      parts[3] = [
        for (final (surah, ayah) in printed.pageStarts)
          (surahs[surah - 1][0] as int) + ayah - 1,
      ];
    }
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i];
      if (p.length != const [114, 30, 60, 604][i] ||
          p.first != 0 ||
          p.last >= ayahs.length ||
          Iterable<int>.generate(p.length - 1).any((j) => p[j] >= p[j + 1])) {
        throw const FormatException('Invalid Quran division');
      }
    }
    return TanzilRepository._(
      List.unmodifiable(ayahs),
      surahs.map((s) => s[2] as String).toList(),
      parts,
      printed,
    );
  }

  @override
  String surahName(int number) => _names[number - 1];

  String _title(int k, int i) =>
      k == 0 ? 'سورة ${_names[i]}' : '${_label[k]} ${i + 1}';

  @override
  List<QuranIndexEntry> index(QuranIndexKind kind) {
    final k = kind.index;
    final p = _parts[k];
    return [
      for (var i = 0; i < p.length; i++)
        QuranIndexEntry(
          _title(k, i),
          '${_prefix[k]}${i + 1}',
          detail: k == 0
              ? '${(i + 1 < p.length ? p[i + 1] : _ayahs.length) - p[i]} آية'
              : '${surahName(_ayahs[p[i]].surah)} · آية ${_ayahs[p[i]].number}',
        ),
    ];
  }

  @override
  QuranPage? page(String? id) {
    final match = RegExp(r'^([sjhpa])([1-9][0-9]*)$').firstMatch(id ?? 's1');
    if (match == null) return null;
    final idNumber = int.tryParse(match[2]!);
    if (idNumber == null) return null;
    final i = idNumber - 1;
    final prefix = match[1]!;
    if (prefix == 'a') {
      if (i >= _ayahs.length) return null;
      final a = _ayahs[i];
      return QuranPage(
        'a$idNumber',
        '${surahName(a.surah)} · آية ${a.number}',
        [a],
        previousId: i == 0 ? null : 'a$i',
        nextId: i + 1 == _ayahs.length ? null : 'a${i + 2}',
      );
    }
    final k = _prefix.indexOf(prefix);
    final p = _parts[k];
    if (i >= p.length) return null;
    final end = i + 1 < p.length ? p[i + 1] : _ayahs.length;
    return QuranPage(
      '$prefix$idNumber',
      _title(k, i),
      _ayahs.getRange(p[i], end),
      previousId: i == 0 ? null : '$prefix$i',
      nextId: i + 1 == p.length ? null : '$prefix${i + 2}',
    );
  }

  @override
  List<QuranIndexEntry> searchAyahs(String query) {
    final needle = searchKey(query);
    if (needle.length < 3 || !RegExp(r'[\u0621-\u064a]').hasMatch(needle)) {
      return const [];
    }
    return [
      for (var i = 0; i < _ayahs.length; i++)
        if (_searchKeys[i].contains(needle))
          QuranIndexEntry(
            '${surahName(_ayahs[i].surah)} · آية ${_ayahs[i].number}',
            'a${i + 1}',
            detail: _ayahs[i].verse,
          ),
    ];
  }
}
