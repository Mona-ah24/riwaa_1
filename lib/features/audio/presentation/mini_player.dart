import 'package:flutter/material.dart';

import '../../../core/theme/riwaa_theme.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import 'audio_controller.dart';

/// مشغل سفلي ثابت فوق شريط التنقل.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.controller, this.onOpen});

  final AudioController controller;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      if (!controller.hasTrack) return const SizedBox.shrink();
      final reciter = controller.reciter!;
      final duration = controller.duration;
      return Padding(
        padding: const EdgeInsets.fromLTRB(17, 4, 17, 8),
        child: Material(
          color: RiwaaColors.green,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: controller.playing ? 'إيقاف مؤقت' : 'تشغيل',
                    onPressed: controller.loading ? null : controller.toggle,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF6EFE0),
                      foregroundColor: RiwaaColors.ink,
                    ),
                    icon: Icon(
                      controller.playing ? Icons.pause : Icons.play_arrow,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${controller.surahLabel} · ${reciter.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          duration == null
                              ? reciter.styleLabel
                              : '${clock(controller.position)} من ${clock(duration)}',
                          style: const TextStyle(
                            color: Color(0xFFCFE0D8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  InitialChip(
                    letter: reciter.initial,
                    background: Colors.transparent,
                    border: RiwaaColors.gold,
                    color: RiwaaColors.gold,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// وقت بالدقائق والثواني بأرقام عربية.
String clock(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return arabicDigits('$minutes:$seconds');
}

class InitialChip extends StatelessWidget {
  const InitialChip({
    super.key,
    required this.letter,
    this.background,
    this.border,
    this.color,
  });

  final String letter;
  final Color? background;
  final Color? border;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: background ?? context.tint,
      borderRadius: BorderRadius.circular(10),
      border: border == null ? null : Border.all(color: border!),
    ),
    child: Text(
      letter,
      style: TextStyle(
        color: color ?? context.brand,
        fontWeight: FontWeight.w700,
        fontSize: 15,
      ),
    ),
  );
}
