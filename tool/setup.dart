import 'dart:io';

void edit(String path, String Function(String) change) {
  final file = File(path);
  final before = file.readAsStringSync();
  final after = change(before);
  if (after != before) file.writeAsStringSync(after);
  stdout.writeln('${after == before ? "بلا تغيير" : "عُدّل"}: $path');
}

void main() {
  edit(
    'android/app/build.gradle.kts',
    // يستبدل المعرّف الذي يولّده Flutter فقط
    (s) => s.replaceFirst('applicationId = "com.riwaa.riwaa_app"',
        'applicationId = "com.riwaa.app"'),
  );
  edit(
    'android/app/src/main/AndroidManifest.xml',
    (s) => s
        .replaceFirst('android:label="riwaa_app"',
            'android:label="\u0631\u0650\u0648\u0627\u0621"')
        .replaceFirst('@mipmap/ic_launcher', '@drawable/ic_riwaa'),
  );
  edit('pubspec.yaml', (s) {
    if (s.contains('- assets/branding/')) return s;
    return s.replaceFirst(
      RegExp(r'^  uses-material-design: true', multiLine: true),
      '  uses-material-design: true\n  assets:\n    - assets/branding/',
    );
  });
}
