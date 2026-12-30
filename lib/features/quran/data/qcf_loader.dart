import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/qcf_layout.dart';

const qcfFontDir = 'assets/fonts/qcf/';

/// null إذا لم يوجد ملف التخطيط؛ يبقى عرض أميري عندها.
Future<QcfLayout?> loadQcfLayout(AssetBundle bundle) async {
  try {
    final json = await bundle.loadString('assets/quran/qcf_layout.json');
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final assets = manifest.listAssets().toSet();
    return QcfLayout.parse(
      json,
      fontsAvailable: [
        'sura_names.ttf',
        for (var n = 1; n <= 604; n++) 'p$n.ttf',
      ].every((f) => assets.contains('$qcfFontDir$f')),
    );
  } catch (e) {
    debugPrint('Riwaa QCF layout unavailable: ${e.runtimeType}');
    return null;
  }
}
