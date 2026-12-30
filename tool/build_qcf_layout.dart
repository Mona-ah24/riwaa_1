// dart run tool/build_qcf_layout.dart <layout.db> <qpc-v2-words.db|qpc-v2.json>
// يدمج تخطيط QUL مع رموز الكلمات في assets/quran/qcf_layout.json.
import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

Never fail(String message) {
  stderr.writeln('خطأ: $message');
  exit(1);
}

int toInt(Object? v) => int.parse('$v');

void main(List<String> args) {
  if (args.length != 2 || !args.every((a) => File(a).existsSync())) {
    fail('مرّر مساري ملف التخطيط ثم ملف الكلمات (sqlite أو json).');
  }
  final layout = sqlite3.open(args[0], mode: OpenMode.readOnly);
  final words = <int, (int, int, String)>{};
  if (args[1].toLowerCase().endsWith('.json')) {
    final data = jsonDecode(File(args[1]).readAsStringSync());
    if (data is! Map<String, dynamic>) fail('ملف الكلمات JSON غير متوقع.');
    for (final row in data.values) {
      if (row is! Map<String, dynamic>) fail('سجل كلمة JSON غير متوقع.');
      words[toInt(row['id'])] = (
        toInt(row['surah']),
        toInt(row['ayah']),
        row['text'] as String,
      );
    }
  } else {
    final script = sqlite3.open(args[1], mode: OpenMode.readOnly);
    for (final row in script.select('SELECT * FROM words')) {
      words[toInt(row['id'] ?? row['word_index'])] = (
        toInt(row['surah']),
        toInt(row['ayah']),
        row['text'] as String,
      );
    }
    script.close();
  }

  final pages = List.generate(604, (_) => <Map<String, Object>>[]);
  var nextWord = 1, names = 0, basmalas = 0;
  final pageOfAyah = <String, int>{};
  for (final row in layout.select(
    'SELECT * FROM pages ORDER BY page_number, line_number',
  )) {
    final page = toInt(row['page_number']);
    if (page < 1 || page > 604) fail('رقم صفحة غير متوقع: $page');
    final type = row['line_type'] as String;
    final centered = toInt(row['is_centered']);
    if (type == 'surah_name') {
      names++;
      pages[page - 1].add({'t': 's', 's': toInt(row['surah_number'])});
    } else if (type == 'basmallah') {
      basmalas++;
      pages[page - 1].add({'t': 'b'});
    } else if (type == 'ayah') {
      final segments = <List<Object>>[];
      final first = toInt(row['first_word_id']);
      final last = toInt(row['last_word_id']);
      if (first != nextWord || last < first) fail('كلمات غير متصلة: $first');
      for (var id = first; id <= last; id++) {
        final word = words[id] ?? fail('كلمة مفقودة: $id');
        final (surah, ayah, code) = word;
        final key = '$surah:$ayah';
        if ((pageOfAyah[key] ??= page) != page) fail('آية على صفحتين: $key');
        if (segments.isNotEmpty &&
            segments.last[0] == surah &&
            segments.last[1] == ayah) {
          segments.last[2] = '${segments.last[2]}$code';
        } else {
          segments.add([surah, ayah, code]);
        }
      }
      nextWord = last + 1;
      pages[page - 1].add({'t': 'a', 'c': centered, 'w': segments});
    } else {
      fail('نوع سطر غير معروف: $type');
    }
  }
  if (nextWord != words.length + 1) fail('كلمات لم توضع في أي سطر');
  if (pageOfAyah.length != 6236) fail('عدد الآيات ${pageOfAyah.length}');
  if (names != 114 || basmalas != 112) fail('سور $names، بسملات $basmalas');
  if (pages.any((p) => p.isEmpty || p.length > 15)) fail('أسطر صفحة غير صحيحة');
  for (final (key, page) in [
    ('1:1', 1),
    ('2:255', 42),
    ('18:1', 293),
    ('114:6', 604),
  ]) {
    if (pageOfAyah[key] != page) fail('$key في صفحة ${pageOfAyah[key]}');
  }

  // بسملة السطر المستقل = كلمات الفاتحة ١ بخط الصفحة الأولى، دون رقم الآية.
  final basmala = [for (var id = 1; id <= 4; id++) words[id]!.$3].join();
  final out = File('assets/quran/qcf_layout.json');
  out.writeAsStringSync(jsonEncode({'basmala': basmala, 'pages': pages}));
  layout.close();
  stdout.writeln('تم: ${out.path} (${out.lengthSync()} بايت)');
}
