import 'package:flutter_test/flutter_test.dart';
import 'package:riwaa_app/features/audio/data/audio_settings.dart';
import 'package:riwaa_app/features/audio/data/bundled_reciters.dart';
import 'package:riwaa_app/features/audio/data/quran_audio_api.dart';
import 'package:riwaa_app/features/audio/domain/playback_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('المدمجة ثمانية قراء بمعرّفات المصدر', () {
    expect(bundledReciters.length, 8);
    expect(
      bundledReciters.map((r) => r.id).toList(),
      [7, 2, 9, 3, 10, 4, 5, 12],
    );
    expect(bundledReciters.every((r) => r.name.trim().isNotEmpty), isTrue);
  });

  test('تحليل رد المصدر يعيد الرابط والحجم', () {
    final audio = QuranAudioApi.parseSurahAudio({
      'audio_file': {
        'audio_url':
            'https://download.quranicaudio.com/qdc/mishari_al_afasy/murattal/18.mp3',
        'file_size': 32172160.0,
      },
    });
    expect(audio.url.host, 'download.quranicaudio.com');
    expect(audio.url.path, endsWith('/18.mp3'));
    expect(audio.fileSize, 32172160);
  });

  test('رابط نسبي من المصدر يُبنى على verses.quran.com', () {
    final audio = QuranAudioApi.parseSurahAudio({
      'audio_file': {'audio_url': 'Alafasy/mp3/001001.mp3'},
    });
    expect(audio.url.toString(), startsWith(QuranAudioApi.versesBase));
  });

  test('رد بلا ملف صوتي يرمي خطأ مفهومًا', () {
    expect(
      () => QuranAudioApi.parseSurahAudio({'audio_file': <String, dynamic>{}}),
      throwsA(isA<Object>()),
    );
  });

  test('توقيتات الآيات تُقرأ، وتغيب عند عدم توفرها', () {
    final starts = QuranAudioApi.parseAyahStarts({
      'audio_file': {
        'timestamps': [
          {'verse_key': '18:1', 'timestamp_from': 0},
          {'verse_key': '18:2', 'timestamp_from': 11180},
        ],
      },
    });
    expect(starts, {1: 0, 2: 11180});
    expect(QuranAudioApi.parseAyahStarts({'audio_file': <String, dynamic>{}}), isNull);
  });

  test('قائمة القراء من المصدر تُقدّم المدمجة بأسمائها', () {
    final reciters = QuranAudioApi.parseReciters({
      'recitations': [
        {
          'id': 7,
          'reciter_name': 'Mishari Rashid al-`Afasy',
          'style': 'Murattal',
          'translated_name': {'name': 'مشاري راشد العفاسي'},
        },
        {
          'id': 1,
          'reciter_name': 'AbdulBaset AbdulSamad',
          'style': 'Mujawwad',
          'translated_name': {'name': 'عبد الباسط عبد الصمد'},
        },
      ],
    });
    expect(reciters.first.id, 7);
    expect(reciters.first.name, 'مشاري راشد العفاسي');
    expect(reciters.any((r) => r.id == 1), isTrue);
  });

  test('التشغيل التلقائي وحده ينتقل، ولا يتجاوز آخر سورة', () {
    expect(PlaybackQueue.next(1, autoplay: true), 2);
    expect(PlaybackQueue.next(1, autoplay: false), isNull);
    expect(PlaybackQueue.next(114, autoplay: true), isNull);
    expect(PlaybackQueue.previous(1), isNull);
    expect(PlaybackQueue.previous(50), 49);
    expect(PlaybackQueue.stopsAtEnd(114, autoplay: true), isTrue);
  });

  test('حالة المشغل تُحفظ وتُستعاد', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = AudioSettings(prefs);
    expect(settings.resume, isNull);
    expect(settings.autoplay, isTrue);
    await settings.setAutoplay(false);
    await settings.setFavorite(7);
    await settings.saveResume(7, 18, const Duration(seconds: 95));

    final restored = AudioSettings(prefs);
    expect(restored.autoplay, isFalse);
    expect(restored.favorite, 7);
    expect(restored.resume?.reciterId, 7);
    expect(restored.resume?.surah, 18);
    expect(restored.resume?.position, const Duration(seconds: 95));

    await restored.setFavorite(null);
    expect(AudioSettings(prefs).favorite, isNull);
  });
}
