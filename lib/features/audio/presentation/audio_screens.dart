import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../../quran/domain/quran_repository.dart';
import '../data/bundled_reciters.dart';
import '../data/download_store.dart';
import '../domain/audio_repository.dart';
import '../domain/reciter.dart';
import 'audio_controller.dart';
import 'mini_player.dart';

class _Surah {
  const _Surah(this.number, this.name, this.ayahs);
  final int number;
  final String name;
  final int ayahs;
}

List<_Surah> _surahList(QuranRepository? quran) => [
  for (var i = 1; i <= 114; i++)
    _Surah(
      i,
      quran?.surahName(i) ?? 'السورة $i',
      quran?.page('s$i')?.ayahs.length ?? 0,
    ),
];

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key, required this.controller, this.quran});

  final AudioController controller;
  final QuranRepository? quran;

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  int tab = 0;
  String query = '';

  AudioController get controller => widget.controller;
  DownloadManager get downloads => controller.downloads;

  @override
  void initState() {
    super.initState();
    controller.refreshReciters();
    // تُقرأ ملفات التنزيل من مساحة التطبيق عند كل فتح، وإلا ظهر التبويب
    // فارغًا بعد إعادة تشغيل التطبيق.
    controller.downloads.refresh();
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['السور', 'القراء', 'التحميلات'];
    return Scaffold(
      appBar: AppBar(
        title: const Text('الصوتيات'),
        actions: [
          IconButton(
            tooltip: 'بحث',
            icon: const Icon(Icons.search),
            onPressed: () => showSearch<void>(
              context: context,
              delegate: _SurahSearch(
                surahs: _surahList(widget.quran),
                reciter: controller.reciter,
                onPick: _play,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 4, 17, 8),
              child: ChoiceStrip(
                labels: labels,
                index: tab,
                onChanged: (value) => setState(() => tab = value),
              ),
            ),
            Expanded(
              child: switch (tab) {
                1 => _RecitersTab(
                  controller: controller,
                  downloads: downloads,
                  onPicked: (reciter) {
                    controller.selectReciter(reciter);
                    setState(() => tab = 0);
                  },
                ),
                2 => _DownloadsTab(
                  controller: controller,
                  downloads: downloads,
                  quran: widget.quran,
                ),
                _ => _SurahsTab(
                  controller: controller,
                  downloads: downloads,
                  surahs: _surahList(widget.quran),
                  onPlay: _play,
                  onDownload: _download,
                  onDelete: _delete,
                  onOpenReciters: () => setState(() => tab = 1),
                ),
              },
            ),
            MiniPlayer(
              controller: controller,
              onOpen: () => setState(() => tab = 0),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _play(_Surah surah, {int? fromAyah}) async {
    final reciter = controller.reciter;
    if (reciter == null) {
      setState(() => tab = 1);
      return;
    }
    await controller.playSurah(reciter, surah.number, fromAyah: fromAyah);
  }

  Future<void> _download(Reciter reciter, int surah) async {
    try {
      final audio = await controller.repository.surahAudio(reciter.id, surah);
      await downloads.start(reciter.id, surah, audio.url);
    } on AudioException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _delete(Reciter reciter, int surah) async {
    final playingThis =
        controller.loaded &&
        controller.surah == surah &&
        controller.reciter?.id == reciter.id;
    final ok = await confirm(
      context,
      playingThis
          ? 'هذه السورة قيد التشغيل. يتوقف التشغيل ثم تُحذف. متابعة؟'
          : 'حذف تنزيل سورة ${widget.quran?.surahName(surah) ?? surah}؟',
      'حذف',
    );
    if (!ok) return;
    if (playingThis) await controller.stop();
    await downloads.delete(reciter.id, surah);
  }
}

Future<bool> confirm(BuildContext context, String message, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

class _SurahsTab extends StatelessWidget {
  const _SurahsTab({
    required this.controller,
    required this.downloads,
    required this.surahs,
    required this.onPlay,
    required this.onDownload,
    required this.onDelete,
    required this.onOpenReciters,
  });

  final AudioController controller;
  final DownloadManager downloads;
  final List<_Surah> surahs;
  final Future<void> Function(_Surah surah, {int? fromAyah}) onPlay;
  final Future<void> Function(Reciter reciter, int surah) onDownload;
  final Future<void> Function(Reciter reciter, int surah) onDelete;
  final VoidCallback onOpenReciters;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, downloads]),
    builder: (context, _) {
      final reciter = controller.reciter;
      final current = controller.surah;
      final visible = reciter == null || current == null
          ? surahs
          : surahs.where((s) => s.number >= current).toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
        children: [
          RowPanel(
            icon: Icons.record_voice_over_outlined,
            title: reciter?.name ?? 'اختر قارئًا',
            subtitle: reciter == null
                ? 'من تبويب القراء'
                : '${reciter.styleLabel} · ${arabicNumber(114)} سورة',
            bronze: reciter != null,
            onTap: onOpenReciters,
          ),
          if (controller.hasTrack) ...[
            const SizedBox(height: 8),
            _NowPlayingCard(
              controller: controller,
              downloads: downloads,
              onDownload: () => onDownload(controller.reciter!, controller.surah!),
              onDelete: () => onDelete(controller.reciter!, controller.surah!),
            ),
          ],
          const SectionTitle('التالي في القائمة'),
          if (visible.isEmpty)
            const EmptyPanel(
              icon: Icons.queue_music_outlined,
              title: 'لا توجد سور بعد',
              detail: 'هذه آخر سورة في المصحف.',
            ),
          for (final surah in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: _SurahRow(
                surah: surah,
                reciter: reciter,
                downloads: downloads,
                playing:
                    controller.playing && controller.surah == surah.number,
                onPlay: () => onPlay(surah),
                onDownload: reciter == null
                    ? null
                    : () => onDownload(reciter, surah.number),
                onDelete: reciter == null
                    ? null
                    : () => onDelete(reciter, surah.number),
                onPause: reciter == null
                    ? null
                    : () => downloads.pause(reciter.id, surah.number),
                onCancel: reciter == null
                    ? null
                    : () => downloads.cancel(reciter.id, surah.number),
              ),
            ),
          TextButton(
            onPressed: () async {
              if (!await launchUrl(Uri.parse(audioAttributionUrl))) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(audioAttributionUrl)),
                  );
                }
              }
            },
            child: const Text(
              audioAttribution,
              textDirection: TextDirection.ltr,
            ),
          ),
        ],
      );
    },
  );
}

class _NowPlayingCard extends StatelessWidget {
  const _NowPlayingCard({
    required this.controller,
    required this.downloads,
    required this.onDownload,
    required this.onDelete,
  });

  final AudioController controller;
  final DownloadManager downloads;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final reciter = controller.reciter!;
    final surah = controller.surah!;
    final duration = controller.duration;
    final position = controller.position;
    final maxMs = (duration ?? const Duration(minutes: 1)).inMilliseconds
        .toDouble();
    final max = maxMs < 1 ? 1.0 : maxMs;
    final value = position.inMilliseconds.toDouble().clamp(0.0, max).toDouble();
    final status = downloads.statusOf(reciter.id, surah);
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 10, 13, 13),
      decoration: BoxDecoration(
        color: RiwaaColors.green,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: controller.favorite == reciter.id
                    ? 'إزالة القارئ المفضّل'
                    : 'قارئ مفضّل',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  controller.favorite == reciter.id
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: RiwaaColors.gold,
                  size: 19,
                ),
                onPressed: () => controller.setFavorite(
                  controller.favorite == reciter.id ? null : reciter.id,
                ),
              ),
              IconButton(
                tooltip: status.state == DownloadState.done
                    ? 'حذف التنزيل'
                    : 'تنزيل السورة',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  status.state == DownloadState.done
                      ? Icons.delete_outline
                      : Icons.download_outlined,
                  color: RiwaaColors.gold,
                  size: 19,
                ),
                onPressed: status.state == DownloadState.done
                    ? onDelete
                    : onDownload,
              ),
              const Spacer(),
              Text(
                controller.error == null ? 'قيد التشغيل الآن' : 'تعذّر التشغيل',
                style: const TextStyle(
                  color: RiwaaColors.gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RiwaaColors.gold.withValues(alpha: .6)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.exposure_zero,
                  color: RiwaaColors.gold.withValues(alpha: .85),
                  size: 34,
                ),
                Text(
                  controller.surahLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${reciter.name} · تلاوة ${reciter.styleLabel}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFCFE0D8), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const _WaveBars(),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: RiwaaColors.gold,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: value,
              max: max,
              onChanged: controller.loaded
                  ? (v) => controller.seek(Duration(milliseconds: v.round()))
                  : null,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                clock(position),
                style: const TextStyle(color: Color(0xFFCFE0D8), fontSize: 11),
              ),
              Text(
                duration == null ? '—' : clock(duration),
                style: const TextStyle(color: Color(0xFFCFE0D8), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'السورة السابقة',
                onPressed: controller.previous,
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
              ),
              const SizedBox(width: 12),
              PlayerControlButton(
                loading: controller.loading,
                playing: controller.playing,
                onPressed: () {
                  debugPrint('Riwaa audio: play button tapped');
                  controller.toggle();
                },
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'السورة التالية',
                onPressed: controller.next,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ],
          ),
          if (controller.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                children: [
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFF3D9A6), fontSize: 12),
                  ),
                  TextButton(
                    onPressed: () {
                  debugPrint('Riwaa audio: play button tapped');
                  controller.toggle();
                },
                    child: const Text(
                      'إعادة المحاولة',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// زر التشغيل المركزي: دوران أثناء التحميل فقط، وإلا تشغيل أو إيقاف.
class PlayerControlButton extends StatelessWidget {
  const PlayerControlButton({
    super.key,
    required this.loading,
    required this.playing,
    required this.onPressed,
  });

  final bool loading;
  final bool playing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 58,
    height: 58,
    child: IconButton.filled(
      tooltip: loading ? 'جارٍ التحميل' : (playing ? 'إيقاف مؤقت' : 'تشغيل'),
      onPressed: loading ? null : onPressed,
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFFF6EFE0),
        foregroundColor: RiwaaColors.ink,
      ),
      icon: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(playing ? Icons.pause : Icons.play_arrow),
    ),
  );
}

class _WaveBars extends StatelessWidget {
  const _WaveBars();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 26,
    width: double.infinity,
    child: CustomPaint(painter: _WavePainter()),
  );
}

class _WavePainter extends CustomPainter {
  static const _heights = [
    6.0, 12.0, 9.0, 16.0, 22.0, 13.0, 8.0, 18.0, 24.0, 15.0, 9.0, 20.0,
    26.0, 14.0, 7.0, 17.0, 23.0, 11.0, 6.0, 19.0, 25.0, 12.0, 8.0, 16.0,
    21.0, 10.0, 6.0, 14.0, 20.0, 9.0, 7.0, 15.0, 18.0, 8.0, 5.0, 12.0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final step = size.width / (_heights.length * 1.6);
    for (var i = 0; i < _heights.length; i++) {
      final x = step * (i * 1.6 + .8);
      final half = _heights[i] / 2;
      brush.color = i % 5 == 0
          ? RiwaaColors.gold
          : RiwaaColors.gold.withValues(alpha: .55);
      canvas.drawLine(
        Offset(x, size.height / 2 - half),
        Offset(x, size.height / 2 + half),
        brush,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => false;
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({
    required this.surah,
    required this.reciter,
    required this.downloads,
    required this.playing,
    required this.onPlay,
    this.onDownload,
    this.onDelete,
    this.onPause,
    this.onCancel,
  });

  final _Surah surah;
  final Reciter? reciter;
  final DownloadManager downloads;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;
  final VoidCallback? onPause;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final status = reciter == null
        ? null
        : downloads.statusOf(reciter!.id, surah.number);
    final state = status?.state ?? DownloadState.idle;
    final (icon, action, tooltip) = switch (state) {
      DownloadState.downloading => (
        Icons.pause_circle_outline,
        onPause,
        'إيقاف التنزيل مؤقتًا',
      ),
      DownloadState.paused || DownloadState.failed => (
        Icons.download_outlined,
        onDownload,
        'استكمال التنزيل',
      ),
      DownloadState.done => (Icons.delete_outline, onDelete, 'حذف التنزيل'),
      DownloadState.idle => (Icons.download_outlined, onDownload, 'تنزيل السورة'),
    };
    final progress = status?.progress;
    return Panel(
      onTap: onPlay,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      child: Row(
        children: [
          IconButton(
            tooltip: playing ? 'إيقاف مؤقت' : 'تشغيل',
            onPressed: onPlay,
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: context.tint,
              foregroundColor: context.brand,
            ),
            icon: Icon(
              playing ? Icons.pause : Icons.play_arrow,
              size: 19,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سورة ${surah.name}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Muted(
                  reciter == null
                      ? '${arabicNumber(surah.ayahs)} آية'
                      : '${reciter!.name} · ${arabicNumber(surah.ayahs)} آية',
                ),
                if (state == DownloadState.downloading)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      backgroundColor: context.line,
                    ),
                  ),
                if (state == DownloadState.paused || state == DownloadState.failed)
                  Muted(
                    status?.note ?? 'متوقف',
                    color: RiwaaColors.gold,
                  ),
              ],
            ),
          ),
          if (state == DownloadState.downloading && onCancel != null)
            IconButton(
              tooltip: 'إلغاء التنزيل',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: onCancel,
              icon: const Icon(Icons.close, size: 18),
            ),
          IconButton(
            tooltip: tooltip,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            onPressed: action,
            icon: Icon(icon, size: 19),
          ),
          if (reciter != null) InitialChip(letter: reciter!.initial),
        ],
      ),
    );
  }
}

class _RecitersTab extends StatelessWidget {
  const _RecitersTab({
    required this.controller,
    required this.downloads,
    required this.onPicked,
  });

  final AudioController controller;
  final DownloadManager downloads;
  final ValueChanged<Reciter> onPicked;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, downloads]),
    builder: (context, _) {
      final reciters = controller.reciters;
      final favorite = controller.favorite;
      return ListView(
        padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
        children: [
          Row(
            children: [
              const SectionTitle('القراء'),
              const Spacer(),
              Muted('${arabicNumber(reciters.length)} قراء'),
            ],
          ),
          if (favorite != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ReciterCard(
                reciter: reciters.firstWhere(
                  (r) => r.id == favorite,
                  orElse: () => reciters.first,
                ),
                favorite: true,
                selected: controller.reciter?.id == favorite,
                onTap: onPicked,
                onFavorite: () => controller.setFavorite(null),
                downloads: downloads,
                wide: true,
              ),
            ),
          TileGrid(
            tiles: [
              for (final reciter in reciters)
                if (reciter.id != favorite)
                  _ReciterCard(
                    reciter: reciter,
                    favorite: false,
                    selected: controller.reciter?.id == reciter.id,
                    onTap: onPicked,
                    onFavorite: () => controller.setFavorite(reciter.id),
                    downloads: downloads,
                  ),
            ],
          ),
          const SizedBox(height: 10),
          Muted(
            audioAttribution,
            align: TextAlign.center,
            color: context.muted,
          ),
        ],
      );
    },
  );
}

class _ReciterCard extends StatelessWidget {
  const _ReciterCard({
    required this.reciter,
    required this.favorite,
    required this.selected,
    required this.onTap,
    required this.onFavorite,
    required this.downloads,
    this.wide = false,
  });

  final Reciter reciter;
  final bool favorite;
  final bool selected;
  final ValueChanged<Reciter> onTap;
  final VoidCallback onFavorite;
  final DownloadManager downloads;
  final bool wide;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: () => onTap(reciter),
    border: selected || favorite ? RiwaaColors.gold : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: favorite ? 'إزالة التفضيل' : 'قارئ مفضّل',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: onFavorite,
              icon: Icon(
                favorite ? Icons.favorite : Icons.favorite_border,
                size: 17,
                color: favorite ? RiwaaColors.gold : context.muted,
              ),
            ),
            const Spacer(),
            if (selected)
              Icon(Icons.check_circle, size: 16, color: context.brand),
          ],
        ),
        Center(
          child: Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.tint,
              border: Border.all(color: RiwaaColors.gold.withValues(alpha: .5)),
            ),
            child: Text(
              reciter.initial,
              style: TextStyle(
                color: RiwaaColors.gold,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          reciter.name,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        Muted('${arabicNumber(114)} سورة', align: TextAlign.center),
        Divider(height: 12, color: context.line),
        Muted(
          downloads.countFor(reciter.id) == 0
              ? '• لم يُحمَّل'
              : '• محمّلة ${arabicNumber(downloads.countFor(reciter.id))}',
          align: wide ? TextAlign.start : TextAlign.center,
        ),
      ],
    ),
  );
}

class _DownloadsTab extends StatelessWidget {
  const _DownloadsTab({
    required this.controller,
    required this.downloads,
    required this.quran,
  });

  final AudioController controller;
  final DownloadManager downloads;
  final QuranRepository? quran;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: downloads,
    builder: (context, _) {
      final rows = downloads.stored;
      if (rows.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(17),
          child: EmptyPanel(
            icon: Icons.download_outlined,
            title: 'لا توجد سور محمّلة',
            detail: 'نزّل سورة من تبويب السور لتشغيلها بلا إنترنت.',
          ),
        );
      }
      final reciters = <int, List<StoredSurah>>{};
      for (final row in rows) {
        reciters.putIfAbsent(row.reciterId, () => []).add(row);
      }
      final bytes = rows.fold<int>(0, (sum, row) => sum + row.bytes);
      return ListView(
        padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
        children: [
          Panel(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                _Stat(
                  value: arabicNumber(rows.length),
                  label: 'سور محمّلة',
                ),
                _Divider(),
                _Stat(value: megabytes(bytes), label: 'المساحة'),
                _Divider(),
                _Stat(
                  value: arabicNumber(reciters.length),
                  label: 'قراء محمّلون',
                ),
              ],
            ),
          ),
          const SectionTitle('السور المحمّلة'),
          for (final entry in reciters.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      controller.reciters
                          .firstWhere(
                            (r) => r.id == entry.key,
                            orElse: () => bundledReciters.first,
                          )
                          .name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final ok = await confirm(
                        context,
                        'حذف كل سور هذا القارئ؟ لا يمكن التراجع.',
                        'حذف الكل',
                      );
                      if (!ok) return;
                      if (controller.reciter?.id == entry.key &&
                          controller.loaded) {
                        await controller.stop();
                      }
                      await downloads.deleteReciter(entry.key);
                    },
                    child: const Text('حذف الكل'),
                  ),
                ],
              ),
            ),
            for (final row in entry.value)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Panel(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      InitialChip(
                        letter: (quran?.surahName(row.surah) ?? 'س').substring(0, 1),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'سورة ${quran?.surahName(row.surah) ?? row.surah}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Muted(megabytes(row.bytes)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: controller.loaded &&
                                controller.surah == row.surah &&
                                controller.reciter?.id == row.reciterId &&
                                controller.playing
                            ? 'إيقاف مؤقت'
                            : 'تشغيل السورة',
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          backgroundColor: context.tint,
                          foregroundColor: context.brand,
                        ),
                        onPressed: () async {
                          final sameTrack =
                              controller.loaded &&
                              controller.surah == row.surah &&
                              controller.reciter?.id == row.reciterId;
                          debugPrint(
                            'Riwaa audio: play downloaded reciter=${row.reciterId} '
                            'surah=${row.surah} sameTrack=$sameTrack',
                          );
                          if (sameTrack) {
                            await controller.toggle();
                            return;
                          }
                          final reciter = controller.reciters.firstWhere(
                            (r) => r.id == row.reciterId,
                            orElse: () => bundledReciters.first,
                          );
                          await controller.playSurah(reciter, row.surah);
                        },
                        icon: Icon(
                          controller.loaded &&
                                  controller.surah == row.surah &&
                                  controller.reciter?.id == row.reciterId &&
                                  controller.playing
                              ? Icons.pause
                              : Icons.play_arrow,
                          size: 19,
                        ),
                      ),
                      IconButton(
                        tooltip: 'حذف',
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          final playingThis =
                              controller.loaded &&
                              controller.surah == row.surah &&
                              controller.reciter?.id == row.reciterId;
                          final ok = await confirm(
                            context,
                            playingThis
                                ? 'هذه السورة قيد التشغيل. يتوقف التشغيل ثم تُحذف. متابعة؟'
                                : 'حذف تنزيل هذه السورة؟',
                            'حذف',
                          );
                          if (!ok) return;
                          if (playingThis) await controller.stop();
                          await downloads.delete(row.reciterId, row.surah);
                        },
                        icon: const Icon(Icons.delete_outline, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      );
    },
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        Muted(label, align: TextAlign.center),
      ],
    ),
  );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 30, color: context.line);
}

String megabytes(int bytes) {
  final mb = bytes / (1024 * 1024);
  return '${arabicDigits(mb.toStringAsFixed(1))} م.ب';
}

class _SurahSearch extends SearchDelegate<void> {
  _SurahSearch({
    required this.surahs,
    required this.reciter,
    required this.onPick,
  });

  final List<_Surah> surahs;
  final Reciter? reciter;
  final Future<void> Function(_Surah surah, {int? fromAyah}) onPick;

  @override
  String get searchFieldLabel => 'ابحث عن سورة';

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => query = '',
      ),
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_forward),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => _list(context);

  @override
  Widget buildSuggestions(BuildContext context) => _list(context);

  Widget _list(BuildContext context) {
    final needle = query.trim();
    final results = needle.isEmpty
        ? surahs
        : surahs.where((s) => s.name.contains(needle)).toList();
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, i) {
        final surah = results[i];
        return ListTile(
          title: Text('سورة ${surah.name}'),
          subtitle: Text('${arabicNumber(surah.ayahs)} آية'),
          onTap: () {
            close(context, null);
            onPick(surah);
          },
        );
      },
    );
  }
}
