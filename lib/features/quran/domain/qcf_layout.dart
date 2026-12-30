import 'dart:convert';

/// كلمات متتالية من آية واحدة داخل سطر، برموز خط الصفحة.
class QcfSegment {
  const QcfSegment(this.surah, this.ayah, this.code);
  final int surah, ayah;
  final String code;
}

enum QcfLineType { surahName, basmala, ayah }

class QcfLine {
  const QcfLine(this.type, {this.surah = 0, this.segments = const []});
  final QcfLineType type;
  final int surah;
  final List<QcfSegment> segments;
}

/// تخطيط مصحف المدينة (١٤٢١هـ) سطرًا بسطر.
class QcfLayout {
  const QcfLayout(this.pages, this.basmala, {this.fontsAvailable = false});
  final List<List<QcfLine>> pages;
  final String basmala;
  final bool fontsAvailable;

  static QcfLayout parse(String json, {bool fontsAvailable = false}) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final pages = [
      for (final page in data['pages'] as List)
        [
          for (final line in page as List)
            switch (line['t']) {
              's' => QcfLine(QcfLineType.surahName, surah: line['s'] as int),
              'b' => const QcfLine(QcfLineType.basmala),
              _ => QcfLine(
                QcfLineType.ayah,
                segments: [
                  for (final w in line['w'] as List)
                    QcfSegment(w[0] as int, w[1] as int, w[2] as String),
                ],
              ),
            },
        ],
    ];
    if (pages.length != 604) throw const FormatException('Invalid QCF pages');
    return QcfLayout(
      pages,
      data['basmala'] as String,
      fontsAvailable: fontsAvailable,
    );
  }

  /// أول آية في كل صفحة: (السورة، الآية).
  Iterable<(int, int)> get pageStarts => pages.map((lines) {
    final first = lines
        .firstWhere((l) => l.type == QcfLineType.ayah)
        .segments
        .first;
    return (first.surah, first.ayah);
  });
}
