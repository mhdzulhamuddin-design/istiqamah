import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/modern_card.dart';
import '../providers/murottal_player.dart';

/// Mini player di bawah Reader: surah, ayat aktif, progres, prev/play/next.
/// Ketuk untuk membuka Audio Player penuh.
class MiniAudioPlayer extends StatelessWidget {
  const MiniAudioPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable:
          Listenable.merge([murottalPlayer.hasContent, murottalPlayer.playing]),
      builder: (context, _) {
        if (!murottalPlayer.hasContent.value) {
          return const SizedBox.shrink();
        }
        final primary = accentColorOnSurface(context);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: ModernCard(
              radius: 18,
              padding: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => context.push('/audio-player'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Icon(
                              Icons.headphones_rounded,
                              color: primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  murottalPlayer.surahName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                ListenableBuilder(
                                  listenable: murottalPlayer.currentAyah,
                                  builder: (context, _) => Text(
                                    murottalPlayer.currentAyah.value == null
                                        ? 'Murottal'
                                        : 'Ayat ${murottalPlayer.currentAyah.value}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: mutedTextColor(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: murottalPlayer.prev,
                            icon: const Icon(Icons.skip_previous),
                            tooltip: 'Sebelumnya',
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: murottalPlayer.togglePlay,
                            icon: Icon(
                              murottalPlayer.playing.value
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_fill,
                              color: primary,
                              size: 34,
                            ),
                            tooltip:
                                murottalPlayer.playing.value ? 'Jeda' : 'Putar',
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: murottalPlayer.next,
                            icon: const Icon(Icons.skip_next),
                            tooltip: 'Berikutnya',
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      StreamBuilder<Duration>(
                        stream: murottalPlayer.player.positionStream,
                        builder: (context, snap) {
                          final total =
                              murottalPlayer.player.duration?.inMilliseconds ??
                                  0;
                          final pos = snap.data?.inMilliseconds ?? 0;
                          final frac =
                              total <= 0 ? 0.0 : (pos / total).clamp(0.0, 1.0);
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: frac,
                              minHeight: 4,
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.12),
                              color: primary,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
