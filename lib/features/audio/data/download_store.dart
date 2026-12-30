import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

enum DownloadState { idle, downloading, paused, done, failed }

class DownloadStatus {
  const DownloadStatus({
    required this.reciterId,
    required this.surah,
    required this.state,
    this.received = 0,
    this.total,
    this.note,
  });

  final int reciterId;
  final int surah;
  final DownloadState state;
  final int received;
  final int? total;
  final String? note;

  /// 0..1 إن عُرف الحجم الكلي.
  double? get progress {
    final total = this.total;
    if (total == null || total <= 0) return null;
    return (received / total).clamp(0, 1);
  }

  DownloadStatus copyWith({
    DownloadState? state,
    int? received,
    int? total,
    String? note,
  }) => DownloadStatus(
    reciterId: reciterId,
    surah: surah,
    state: state ?? this.state,
    received: received ?? this.received,
    total: total ?? this.total,
    note: note,
  );
}

/// ملف صوتي محفوظ داخل مساحة التطبيق الخاصة.
class StoredSurah {
  const StoredSurah(this.reciterId, this.surah, this.bytes);
  final int reciterId;
  final int surah;
  final int bytes;
}

/// تنزيل السور وإدارتها: ملفات كاملة، وملفات جزئية تُستكمل.
class DownloadManager extends ChangeNotifier {
  DownloadManager({http.Client? client, Future<Directory> Function()? root})
    : _client = client ?? http.Client(),
      _root = root ?? _appAudioDirectory;

  final http.Client _client;
  final Future<Directory> Function() _root;
  final _status = <String, DownloadStatus>{};
  final _jobs = <String, _Job>{};
  List<StoredSurah> _stored = const [];

  /// نسخة محفوظة من قائمة الملفات الكاملة، تُحدَّث بـ refresh.
  List<StoredSurah> get stored => _stored;

  int countFor(int reciterId) =>
      _stored.where((row) => row.reciterId == reciterId).length;

  static String keyOf(int reciterId, int surah) => '$reciterId/$surah';

  static Future<Directory> _appAudioDirectory() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}audio');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  DownloadStatus statusOf(int reciterId, int surah) =>
      _status[keyOf(reciterId, surah)] ??
      DownloadStatus(
        reciterId: reciterId,
        surah: surah,
        state: DownloadState.idle,
      );

  bool isDownloading(int reciterId, int surah) =>
      statusOf(reciterId, surah).state == DownloadState.downloading;

  Future<Directory> _reciterDir(int reciterId) async {
    final root = await _root();
    final dir = Directory(
      '${root.path}${Platform.pathSeparator}$reciterId',
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _file(int reciterId, int surah) async => File(
    '${(await _reciterDir(reciterId)).path}'
    '${Platform.pathSeparator}$surah.mp3',
  );

  Future<File> _part(int reciterId, int surah) async => File(
    '${(await _reciterDir(reciterId)).path}'
    '${Platform.pathSeparator}$surah.part',
  );

  /// الملف المحلي إن اكتمل، وإلا null (فيتشغّل من البث).
  Future<File?> localFile(int reciterId, int surah) async {
    final file = await _file(reciterId, surah);
    return await file.exists() && await file.length() > 0 ? file : null;
  }

  /// يقرأ الملفات الكاملة من مساحة التطبيق ويحدّث النسخة المحفوظة.
  Future<void> refresh() async {
    try {
      _stored = await scan();
    } on Exception {
      _stored = const [];
    }
    notifyListeners();
  }

  Future<List<StoredSurah>> scan() async {
    final root = await _root();
    if (!await root.exists()) return const [];
    final rows = <StoredSurah>[];
    await for (final entry in root.list()) {
      if (entry is! Directory) continue;
      final reciterId = int.tryParse(entry.path.split(Platform.pathSeparator).last);
      if (reciterId == null) continue;
      await for (final file in entry.list()) {
        final name = file.path.split(Platform.pathSeparator).last;
        if (file is! File || !name.endsWith('.mp3')) continue;
        final surah = int.tryParse(name.substring(0, name.length - 4));
        if (surah == null) continue;
        rows.add(StoredSurah(reciterId, surah, await file.length()));
      }
    }
    return rows;
  }

  /// يبدأ التنزيل أو يستكمله. الملف الجزئي يبقى عند الإيقاف المؤقت.
  Future<void> start(int reciterId, int surah, Uri url) async {
    final key = keyOf(reciterId, surah);
    if (_jobs.containsKey(key)) return;
    _set(
      DownloadStatus(
        reciterId: reciterId,
        surah: surah,
        state: DownloadState.downloading,
      ),
    );
    final job = _Job();
    _jobs[key] = job;
    final part = await _part(reciterId, surah);
    var existing = await part.exists() ? await part.length() : 0;
    try {
      final request = http.Request('GET', url);
      if (existing > 0) {
        request.headers['Range'] = 'bytes=$existing-';
      }
      final response = await _client.send(request);
      var note = '';
      if (response.statusCode == 200 && existing > 0) {
        // الخادم لا يدعم الاستكمال: نبدأ من جديد ونخبر المستخدم.
        existing = 0;
        note = 'الخادم لا يدعم الاستكمال، بدأ التنزيل من جديد';
      } else if (response.statusCode != 200 && response.statusCode != 206) {
        throw http.ClientException('حالة ${response.statusCode}');
      }
      final sink = part.openWrite(
        mode: existing > 0 ? FileMode.append : FileMode.write,
      );
      job.sink = sink;
      final total = response.contentLength;
      var received = existing;
      _set(
        DownloadStatus(
          reciterId: reciterId,
          surah: surah,
          state: DownloadState.downloading,
          received: received,
          total: total == null ? null : total + existing,
          note: note.isEmpty ? null : note,
        ),
      );
      final completer = Completer<void>();
      job.subscription = response.stream.listen(
        (chunk) {
          sink.add(chunk);
          received += chunk.length;
          _set(
            DownloadStatus(
              reciterId: reciterId,
              surah: surah,
              state: DownloadState.downloading,
              received: received,
              total: total == null ? null : total + existing,
              note: note.isEmpty ? null : note,
            ),
          );
        },
        onError: (Object error) {
          if (!completer.isCompleted) completer.completeError(error);
        },
        onDone: () {
          if (!completer.isCompleted) completer.complete();
        },
        cancelOnError: true,
      );
      await completer.future;
      await sink.flush();
      await sink.close();
      if (job.cancelled) return;
      final file = await _file(reciterId, surah);
      if (await file.exists()) await file.delete();
      await part.rename(file.path);
      _set(
        DownloadStatus(
          reciterId: reciterId,
          surah: surah,
          state: DownloadState.done,
          received: received,
          total: received,
          note: note.isEmpty ? null : note,
        ),
      );
      await refresh();
    } catch (error) {
      if (job.cancelled) return;
      _set(
        DownloadStatus(
          reciterId: reciterId,
          surah: surah,
          state: DownloadState.failed,
          note: 'تعذّر إكمال التنزيل',
        ),
      );
    } finally {
      _jobs.remove(key);
    }
  }

  /// إيقاف مؤقت: يبقى الملف الجزئي للاستكمال لاحقًا.
  Future<void> pause(int reciterId, int surah) async {
    final job = _jobs.remove(keyOf(reciterId, surah));
    if (job == null) return;
    job.cancelled = true;
    await job.subscription?.cancel();
    await job.sink?.close();
    final status = statusOf(reciterId, surah);
    _set(status.copyWith(state: DownloadState.paused, note: 'متوقف'));
  }

  /// إلغاء نهائي: يحذف الملف الجزئي.
  Future<void> cancel(int reciterId, int surah) async {
    await pause(reciterId, surah);
    final part = await _part(reciterId, surah);
    if (await part.exists()) await part.delete();
    _set(
      DownloadStatus(
        reciterId: reciterId,
        surah: surah,
        state: DownloadState.idle,
      ),
    );
  }

  Future<void> delete(int reciterId, int surah) async {
    await pause(reciterId, surah);
    for (final file in [await _file(reciterId, surah), await _part(reciterId, surah)]) {
      if (await file.exists()) await file.delete();
    }
    _status.remove(keyOf(reciterId, surah));
    await refresh();
  }

  Future<void> deleteReciter(int reciterId) async {
    final dir = await _reciterDir(reciterId);
    if (await dir.exists()) await dir.delete(recursive: true);
    _status.removeWhere((key, _) => key.startsWith('$reciterId/'));
    await refresh();
  }

  void _set(DownloadStatus status) {
    _status[keyOf(status.reciterId, status.surah)] = status;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final job in _jobs.values) {
      job.cancelled = true;
      job.subscription?.cancel();
      job.sink?.close();
    }
    _jobs.clear();
    super.dispose();
  }
}

class _Job {
  bool cancelled = false;
  StreamSubscription<List<int>>? subscription;
  IOSink? sink;
}
