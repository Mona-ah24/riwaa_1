import 'dart:convert';

import 'package:flutter/services.dart';

/// خريطة صفحات المصحف: أول إزاحة آية في كل صفحة (٦٠٤ صفحات).
class QuranPages {
  const QuranPages(this._starts);

  static const total = 604;
  static const asset = 'assets/quran/index.json';

  final List<int> _starts;

  bool get known => _starts.length == total;

  /// رقم الصفحة (١..٦٠٤) التي تقع فيها الإزاحة، أو 0 إذا لم تُعرف.
  int pageOf(int offset) {
    if (!known) return 0;
    var page = 1;
    for (var i = 0; i < _starts.length; i++) {
      if (_starts[i] <= offset) {
        page = i + 1;
      } else {
        break;
      }
    }
    return page;
  }

  /// عدد الصفحات التي يغطيها مقدار من الآيات.
  int pagesBetween(int from, int to) {
    if (!known) return 0;
    return (pageOf(to - 1) - pageOf(from) + 1).clamp(1, total);
  }

  static Future<QuranPages> load(AssetBundle bundle) async {
    try {
      final data = jsonDecode(await bundle.loadString(asset));
      final pages = (data as Map<String, dynamic>)['pages'];
      if (pages is! List) return const QuranPages([]);
      return QuranPages(List.unmodifiable(pages.cast<int>()));
    } catch (_) {
      return const QuranPages([]);
    }
  }
}
