import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../data/qcf_loader.dart';
import '../domain/qcf_layout.dart';
import '../domain/quran_repository.dart';

final _fonts = <String, Future<void>>{};

/// يحمّل الخط عند أول حاجة إليه فقط.
Future<void> _font(String name) => _fonts[name] ??= (FontLoader('qcf_$name')
      ..addFont(rootBundle.load('$qcfFontDir$name.ttf')))
    .load();

class QcfPage extends StatefulWidget {
  const QcfPage({
    super.key,
    required this.layout,
    required this.number,
    required this.repository,
    required this.ayahs,
    required this.juz,
    required this.marked,
    required this.onAyah,
    required this.fallback,
  });
  final QcfLayout layout;
  final int number, juz;
  final QuranRepository repository;
  final List<QuranAyah> ayahs;
  final int? marked;
  final void Function(QuranAyah) onAyah;
  final Widget fallback;

  @override
  State<QcfPage> createState() => _QcfPageState();
}

class _QcfPageState extends State<QcfPage> {
  late final Future<void> _ready = Future.wait([
    _font('p${widget.number}'),
    _font('p1'),
    _font('sura_names'),
  ]);
  late final _taps = {
    for (final a in widget.ayahs)
      (a.surah, a.number): TapGestureRecognizer()
        ..onTap = () => widget.onAyah(a),
  };

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  TextStyle _style(double size) => TextStyle(
    fontFamily: 'qcf_p${widget.number}',
    fontSize: size,
    height: 1.7,
  );

  /// حجم واحد لكل الصفحة كي تبقى نسب الأسطر كالمطبوع.
  double _fit(List<QcfLine> lines, double width, double slot) {
    var widest = 0.0;
    for (final line in lines) {
      if (line.type != QcfLineType.ayah) continue;
      final painter = TextPainter(
        text: TextSpan(
          text: line.segments.map((s) => s.code).join(),
          style: _style(100),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      widest = max(widest, painter.width);
      painter.dispose();
    }
    return min(widest == 0 ? 100.0 : width * 100 / widest, slot / 1.7);
  }

  Widget _line(QcfLine line, double size) {
    switch (line.type) {
      case QcfLineType.surahName:
        final style = TextStyle(
          fontFamily: 'qcf_sura_names',
          fontSize: size * 1.3,
          color: context.ink,
        );
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 1),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: RiwaaColors.gold),
            borderRadius: BorderRadius.circular(8),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              children: [
                Text('surah', style: style),
                const SizedBox(width: 6),
                Text('${line.surah}'.padLeft(3, '0'), style: style),
              ],
            ),
          ),
        );
      case QcfLineType.basmala:
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.layout.basmala,
            textDirection: TextDirection.rtl,
            textScaler: TextScaler.noScaling,
            semanticsLabel: 'بسم الله الرحمن الرحيم',
            style: TextStyle(
              fontFamily: 'qcf_p1',
              fontSize: size,
              color: context.ink,
            ),
          ),
        );
      case QcfLineType.ayah:
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              children: [
                for (final s in line.segments)
                  TextSpan(
                    text: s.code,
                    recognizer: _taps[(s.surah, s.ayah)],
                    semanticsLabel: _verse(s),
                    style: _isMarked(s)
                        ? TextStyle(
                            backgroundColor: RiwaaColors.gold.withAlpha(70),
                          )
                        : null,
                  ),
              ],
            ),
            style: _style(size).copyWith(color: context.ink),
            textDirection: TextDirection.rtl,
            textScaler: TextScaler.noScaling,
            softWrap: false,
          ),
        );
    }
  }

  String? _verse(QcfSegment s) {
    for (final a in widget.ayahs) {
      if (a.surah == s.surah && a.number == s.ayah) return a.verse;
    }
    return null;
  }

  bool _isMarked(QcfSegment s) => widget.ayahs.any(
    (a) =>
        a.offset == widget.marked && a.surah == s.surah && a.number == s.ayah,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.hasError) return widget.fallback;
      if (snapshot.connectionState != ConnectionState.done) {
        return const SizedBox.expand();
      }
      final lines = widget.layout.pages[widget.number - 1];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          children: [
            Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Muted(
                  'سورة ${widget.repository.surahName(widget.ayahs.first.surah)}',
                ),
                Muted('الجزء ${arabicNumber(widget.juz)}'),
              ],
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  // في الوضع الأفقي نمرّر بدل تصغير الخط.
                  final height = max(box.maxHeight, box.maxWidth * 1.7);
                  final slot = height / 15;
                  final size = _fit(lines, box.maxWidth, slot);
                  return SingleChildScrollView(
                    child: SizedBox(
                      height: height,
                      // الصفحتان الأولى والثانية ٨ أسطر في الوسط.
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final line in lines)
                            SizedBox(
                              height: slot,
                              width: box.maxWidth,
                              child: Center(child: _line(line, size)),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
