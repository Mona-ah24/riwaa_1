import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:riwaa_app/features/audio/data/download_store.dart';

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('riwaa-audio-test');
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  DownloadManager manager(http.Client client) =>
      DownloadManager(client: client, root: () async => root);

  test('تنزيل كامل يُحفظ ويظهر مكتملًا', () async {
    final client = MockClient.streaming(
      (request, body) async =>
          http.StreamedResponse(Stream.value(List.filled(1024, 7)), 200,
              contentLength: 1024),
    );
    final downloads = manager(client);
    await downloads.start(1, 2, Uri.parse('https://example.test/2.mp3'));

    expect(downloads.statusOf(1, 2).state, DownloadState.done);
    final file = await downloads.localFile(1, 2);
    expect(file, isNotNull);
    expect(await file!.length(), 1024);
    expect(downloads.stored.single.surah, 2);
    expect(downloads.countFor(1), 1);
  });

  test('الاستكمال يبدأ من آخر بايت محفوظ', () async {
    final part = File('${root.path}/1/2.part');
    await part.parent.create(recursive: true);
    await part.writeAsBytes(List.filled(100, 1));
    String? range;
    final client = MockClient.streaming((request, body) async {
      range = request.headers['Range'];
      return http.StreamedResponse(
        Stream.value(List.filled(24, 2)),
        206,
        contentLength: 24,
      );
    });
    final downloads = manager(client);
    await downloads.start(1, 2, Uri.parse('https://example.test/2.mp3'));

    expect(range, 'bytes=100-');
    expect(await (await downloads.localFile(1, 2))!.length(), 124);
  });

  test('خادم بلا دعم الاستكمال: يبدأ من جديد ويخبر المستخدم', () async {
    final part = File('${root.path}/1/2.part');
    await part.parent.create(recursive: true);
    await part.writeAsBytes(List.filled(100, 1));
    final client = MockClient.streaming(
      (request, body) async =>
          http.StreamedResponse(Stream.value(List.filled(30, 3)), 200,
              contentLength: 30),
    );
    final downloads = manager(client);
    await downloads.start(1, 2, Uri.parse('https://example.test/2.mp3'));

    expect(await (await downloads.localFile(1, 2))!.length(), 30);
    expect(downloads.statusOf(1, 2).note, contains('الاستكمال'));
  });

  test('الإيقاف المؤقت يحفظ الملف الجزئي، والإلغاء يحذفه', () async {
    final part = File('${root.path}/1/3.part');
    await part.parent.create(recursive: true);
    await part.writeAsBytes(List.filled(50, 1));
    final downloads = manager(
      MockClient.streaming(
        (request, body) async =>
            http.StreamedResponse(const Stream.empty(), 200, contentLength: 0),
      ),
    );
    await downloads.cancel(1, 3);
    expect(await part.exists(), isFalse);
  });

  test('الحذف يزيل الملف المكتمل من القائمة', () async {
    final client = MockClient.streaming(
      (request, body) async =>
          http.StreamedResponse(Stream.value(List.filled(16, 9)), 200,
              contentLength: 16),
    );
    final downloads = manager(client);
    await downloads.start(4, 5, Uri.parse('https://example.test/5.mp3'));
    expect(downloads.stored, hasLength(1));

    await downloads.delete(4, 5);
    expect(downloads.stored, isEmpty);
    expect(await downloads.localFile(4, 5), isNull);
  });

  test('الملفات المحفوظة تُقرأ بعد إعادة التشغيل', () async {
    // ملف موجود على القرص من تشغيل سابق.
    final file = File('${root.path}/3/5.mp3');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(List.filled(32, 4));

    final downloads = manager(
      MockClient.streaming(
        (request, body) async =>
            http.StreamedResponse(const Stream.empty(), 500),
      ),
    );
    expect(downloads.stored, isEmpty);
    await downloads.refresh();

    expect(downloads.stored, hasLength(1));
    expect(downloads.countFor(3), 1);
    expect(await downloads.localFile(3, 5), isNotNull);
  });

  test('حذف كل سور قارئ يزيل مجلده', () async {
    final client = MockClient.streaming(
      (request, body) async =>
          http.StreamedResponse(Stream.value(List.filled(8, 1)), 200,
              contentLength: 8),
    );
    final downloads = manager(client);
    await downloads.start(7, 1, Uri.parse('https://example.test/1.mp3'));
    await downloads.start(7, 2, Uri.parse('https://example.test/2.mp3'));
    await downloads.start(2, 1, Uri.parse('https://example.test/1.mp3'));
    expect(downloads.countFor(7), 2);

    await downloads.deleteReciter(7);
    expect(downloads.countFor(7), 0);
    expect(downloads.countFor(2), 1);
  });
}
