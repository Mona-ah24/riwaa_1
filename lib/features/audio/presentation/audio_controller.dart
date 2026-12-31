import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../data/audio_settings.dart';
import '../data/bundled_reciters.dart';
import '../data/download_store.dart';
import '../domain/audio_repository.dart';
import '../domain/playback_queue.dart';
import '../domain/reciter.dart';

/// مشغل التلاوة: حالة واحدة للتطبيق، يبقى مع الشاشات كلها.
///
/// المشغل نفسه لا يُنشأ إلا عند أول طلب تشغيل، حتى لا تلمس الشاشات
/// الصوت في بيئات لا تدعمه (مثل الاختبارات).
class AudioController extends ChangeNotifier {
  AudioController({
    required this.settings,
    required this.repository,
    required this.downloads,
    AudioPlayer? player,
  }) : _player = player {
    final resume = settings.resume;
    if (resume != null) {
      final reciter = _reciterById(resume.reciterId);
      if (reciter != null) {
        _reciter = reciter;
        _surah = resume.surah;
        _position = resume.position;
        _restored = true;
      }
    }
  }

  final AudioSettings settings;
  final AudioRepository repository;
  final DownloadManager downloads;

  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  List<Reciter> _reciters = bundledReciters;
  Reciter? _reciter;
  int? _surah;
  bool _playing = false;
  bool _loading = false;
  bool _restored = false;
  bool _loaded = false;
  String? _error;
  Duration _position = Duration.zero;
  Duration? _duration;
  final _starts = <String, AyahStarts?>{};

  /// يُنادى عند نهاية السورة، لتسجيل تقدم ختمة الاستماع.
  void Function(int surah)? onSurahFinished;
  void Function(int surah)? onSurahStarted;
  String Function(int surah)? surahName;

  List<Reciter> get reciters => _reciters;
  Reciter? get reciter => _reciter;
  int? get surah => _surah;
  bool get playing => _playing;
  bool get loading => _loading;
  bool get loaded => _loaded;
  bool get restored => _restored;
  String? get error => _error;
  Duration get position => _position;
  Duration? get duration => _duration;
  bool get autoplay => settings.autoplay;
  int? get favorite => settings.favorite;
  bool get hasTrack => _reciter != null && _surah != null;

  String get surahLabel =>
      surahName?.call(_surah ?? 1) ?? 'سورة ${_surah ?? ''}';

  Reciter? _reciterById(int id) =>
      _reciters.where((r) => r.id == id).firstOrNull;

  /// تحديث قائمة المصدر عند توفر الإنترنت. تفشل بهدوء وتبقى المدمجة.
  Future<void> refreshReciters() async {
    try {
      final remote = await repository.reciters();
      if (remote.isNotEmpty) {
        _reciters = remote;
        _reciter ??= _reciterById(settings.favorite ?? -1);
        notifyListeners();
      }
    } on Exception catch (e) {
      debugPrint('Riwaa reciters not refreshed: ${e.runtimeType}');
    }
  }

  Future<void> setFavorite(int? id) async {
    await settings.setFavorite(id);
    notifyListeners();
  }

  Future<void> setAutoplay(bool value) async {
    await settings.setAutoplay(value);
    notifyListeners();
  }

  void selectReciter(Reciter reciter) {
    _reciter = reciter;
    notifyListeners();
  }

  /// تشغيل سورة، ويمكن البدء من آية إذا وفر المصدر توقيتاتها.
  Future<void> playSurah(
    Reciter reciter,
    int surah, {
    int? fromAyah,
    bool restart = true,
  }) async {
    debugPrint(
      'Riwaa audio: playSurah reciter=${reciter.id} surah=$surah '
      'fromAyah=$fromAyah restart=$restart',
    );
    _reciter = reciter;
    _surah = surah;
    _restored = false;
    await _load(fromAyah: fromAyah, restart: restart);
  }

  /// متابعة السورة المحفوظة من موضع التوقف.
  Future<void> resumeSaved() async {
    if (!hasTrack) return;
    await _load(restart: false);
  }

  Future<void> _load({int? fromAyah, bool restart = true}) async {
    final reciter = _reciter;
    final surah = _surah;
    if (reciter == null || surah == null) {
      debugPrint('Riwaa audio: _load skipped, no reciter or surah');
      return;
    }
    debugPrint('Riwaa audio: _load start reciter=${reciter.id} surah=$surah');
    _loading = true;
    _error = null;
    notifyListeners();
    final player = _ensurePlayer();
    try {
      final local = await downloads.localFile(reciter.id, surah);
      debugPrint('Riwaa audio: downloaded copy = ${local?.path ?? 'none'}');
      final tag = MediaItem(
        id: '${reciter.id}-$surah',
        album: 'رِواء',
        title: 'سورة ${surahName?.call(surah) ?? surah}',
        artist: reciter.name,
      );
      // المصادر بالترتيب: الملف المحمّل، ثم رابط المصدر، ثم مرآة بديلة.
      // الروابط قد تتغير أو يتعثّر الاتصال، فننتقل للتالي بدل الفشل مباشرة.
      final urls = <Uri>[
        if (local != null) Uri.file(local.path),
        (await repository.surahAudio(reciter.id, surah)).url,
        if (_mirrorSurahs.contains(reciter.id))
          Uri.parse(
            'https://server8.mp3quran.net/afs/'
            '${surah.toString().padLeft(3, '0')}.mp3',
          ),
      ];
      var start = restart ? Duration.zero : _position;
      if (fromAyah != null) {
        final starts = await ayahStarts(surah);
        final ms = starts?[fromAyah];
        if (ms != null) start = Duration(milliseconds: ms);
      }
      Object? lastError;
      var ready = false;
      for (final url in urls) {
        debugPrint('Riwaa audio: trying $url');
        try {
          await player
              .setAudioSource(
                AudioSource.uri(url, tag: tag),
                initialPosition: start,
              )
              .timeout(const Duration(seconds: 30));
          ready = true;
          debugPrint('Riwaa audio: source ready from $url');
          break;
        } catch (error) {
          lastError = error;
          debugPrint('Riwaa audio: source failed $url -> $error');
          await player.stop();
        }
      }
      if (!ready) {
        throw lastError is Exception
            ? lastError
            : const AudioException('تعذّر التشغيل');
      }
      _loaded = true;
      _restored = false;
      _duration = player.duration ?? _duration;
      _playing = true;
      // play() لا تكتمل إلا بالتوقف أو الانتهاء، فلا تُنتظر هنا وإلا بقي
      // زر التشغيل في حالة تحميل ما دام الصوت شغالًا.
      _loading = false;
      notifyListeners();
      debugPrint('Riwaa audio: calling play()');
      unawaited(
        player.play().catchError((Object error) {
          debugPrint('Riwaa audio: play() error -> $error');
        }),
      );
      onSurahStarted?.call(surah);
      await settings.saveResume(reciter.id, surah, start);
    } on AudioException catch (e) {
      debugPrint('Riwaa audio: audio exception -> ${e.message}');
      _fail(e.message);
    } on Exception catch (e) {
      debugPrint('Riwaa audio: load failed -> ${e.runtimeType}: $e');
      _fail('تعذّر التشغيل. تحقق من الاتصال ثم أعد المحاولة.');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _fail(String message) {
    debugPrint('Riwaa audio: fail -> $message');
    _error = message;
    _playing = false;
    _loading = false;
    // لا إعادة محاولة تلقائية: التشغيل يدوي بقرار المستخدم.
    notifyListeners();
  }

  /// مرشحو المرآة البديلة (mp3quran) لمن لهم ملفات مطابقة.
  static const _mirrorSurahs = {7};

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    _player = player;
    _stateSub = player.playerStateStream.listen((state) {
      debugPrint(
        'Riwaa audio: state playing=${state.playing} '
        'processing=${state.processingState}',
      );
      final playing = state.playing && state.processingState != ProcessingState.completed;
      if (playing != _playing) {
        _playing = playing;
        notifyListeners();
      }
      if (state.processingState == ProcessingState.completed) _onCompleted();
    });
    _positionSub = player.positionStream.listen((value) {
      _position = value;
      notifyListeners();
    });
    _durationSub = player.durationStream.listen((value) {
      if (value == null || value == _duration) return;
      _duration = value;
      notifyListeners();
    });
    return player;
  }

  void _onCompleted() {
    final surah = _surah;
    final reciter = _reciter;
    if (surah == null || reciter == null) return;
    _playing = false;
    _position = _duration ?? _position;
    notifyListeners();
    onSurahFinished?.call(surah);
    settings.saveResume(reciter.id, surah, Duration.zero);
    final nextSurah = PlaybackQueue.next(surah, autoplay: autoplay);
    if (nextSurah == null) return;
    playSurah(reciter, nextSurah);
  }

  Future<void> toggle() async {
    debugPrint(
      'Riwaa audio: toggle tapped hasTrack=$hasTrack loaded=$_loaded '
      'restored=$_restored playing=$_playing reciter=${_reciter?.id} '
      'surah=$_surah',
    );
    if (!hasTrack) {
      debugPrint('Riwaa audio: toggle ignored, no track selected');
      return;
    }
    if (!_loaded || _restored) {
      await _load(restart: _restored ? false : true);
      return;
    }
    final player = _player;
    if (player == null) return;
    if (_playing) {
      await player.pause();
      _playing = false;
      _savePosition();
    } else {
      // نفس السبب: لا ننتظر اكتمال play.
      unawaited(player.play());
      _playing = true;
    }
    notifyListeners();
  }

  Future<void> next() async {
    final surah = _surah;
    final reciter = _reciter;
    if (surah == null || reciter == null) return;
    final target = PlaybackQueue.next(surah, autoplay: true);
    if (target == null) return;
    await playSurah(reciter, target);
  }

  Future<void> previous() async {
    final surah = _surah;
    final reciter = _reciter;
    if (surah == null || reciter == null) return;
    final target = PlaybackQueue.previous(surah);
    if (target == null) return;
    await playSurah(reciter, target);
  }

  Future<void> seek(Duration position) async {
    _position = position;
    notifyListeners();
    await _player?.seek(position);
    _savePosition();
  }

  void _savePosition() {
    final reciter = _reciter;
    final surah = _surah;
    if (reciter == null || surah == null) return;
    settings.saveResume(reciter.id, surah, _position);
  }

  /// توقيتات بداية الآيات، أو null إذا لم يوفرها المصدر لهذه السورة.
  Future<AyahStarts?> ayahStarts(int surah) async {
    final reciter = _reciter;
    if (reciter == null) return null;
    final key = '${reciter.id}/$surah';
    if (_starts.containsKey(key)) return _starts[key];
    try {
      final starts = await repository.ayahStarts(reciter.id, surah);
      _starts[key] = starts;
      return starts;
    } on Exception {
      // لا نخزّن الفشل، فقد يكون انقطاعًا مؤقتًا.
      return null;
    }
  }

  /// إيقاف وإغلاق المشغل (زر الإغلاق في المشغل السفلي).
  Future<void> stop() async {
    await _player?.stop();
    _playing = false;
    _loaded = false;
    _position = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _player?.dispose();
    super.dispose();
  }
}
