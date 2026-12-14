import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../providers/audio_settings_provider.dart';
import '../providers/murottal_player.dart';

/// Audio Player penuh: info surah/ayat, seek, kontrol, qari, repeat,
/// dan Pengaturan Murottal (highlight, auto scroll, auto next).
class AudioPlayerPage extends StatelessWidget {
  const AudioPlayerPage({super.key});

  static String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final settings = AudioSettingsProvider();
    final primary = accentColorOnSurface(context);

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          const AppPageHeader(
            icon: Icons.headphones_rounded,
            eyebrow: 'Pemutar Murottal',
            title: 'Murottal',
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                  16, 8, 16, AppSpacing.bottomContentWithSafeArea(context)),
              children: [
                // Info surah & ayat aktif
                ModernCard(
                  dark: true,
                  radius: 24,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.20),
                          ),
                        ),
                        child: const Icon(
                          Icons.headphones_rounded,
                          color: AppColors.goldLight,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        murottalPlayer.surahName.isEmpty
                            ? 'Belum ada audio'
                            : murottalPlayer.surahName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ListenableBuilder(
                        listenable: murottalPlayer.currentAyah,
                        builder: (context, _) => Text(
                          murottalPlayer.currentAyah.value == null
                              ? 'Pilih surah di halaman baca'
                              : 'Ayat ${murottalPlayer.currentAyah.value}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      ListenableBuilder(
                        listenable: murottalPlayer.syncReady,
                        builder: (context, _) => Text(
                          murottalPlayer.syncReady.value
                              ? 'Sinkronisasi ayat aktif'
                              : 'Sinkronisasi ayat tidak tersedia untuk audio ini.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: murottalPlayer.syncReady.value
                                ? AppColors.goldLight
                                : Colors.white.withValues(alpha: 0.55),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ModernCard(
                  radius: 24,
                  padding: const EdgeInsets.fromLTRB(6, 4, 6, 16),
                  child: Column(
                    children: [
                      // Seek bar
                      StreamBuilder<Duration>(
                        stream: murottalPlayer.player.positionStream,
                        builder: (context, snap) {
                          final total =
                              murottalPlayer.player.duration ?? Duration.zero;
                          final pos = snap.data ?? Duration.zero;
                          return Column(
                            children: [
                              Slider(
                                value: pos.inMilliseconds
                                    .clamp(0, total.inMilliseconds)
                                    .toDouble(),
                                max: (total.inMilliseconds <= 0
                                        ? 1
                                        : total.inMilliseconds)
                                    .toDouble(),
                                activeColor: primary,
                                onChanged: (v) => murottalPlayer.seekTo(
                                  Duration(milliseconds: v.round()),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(_fmt(pos),
                                        style: const TextStyle(fontSize: 12)),
                                    Text(_fmt(total),
                                        style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      // Kontrol utama
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => murottalPlayer.seekTo(
                                murottalPlayer.player.position -
                                    const Duration(seconds: 10)),
                            icon: const Icon(Icons.replay_10, size: 32),
                            tooltip: 'Mundur 10 detik',
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: murottalPlayer.prev,
                            icon: const Icon(Icons.skip_previous, size: 40),
                            tooltip: 'Ayat sebelumnya',
                          ),
                          const SizedBox(width: 8),
                          ListenableBuilder(
                            listenable: murottalPlayer.playing,
                            builder: (context, _) => IconButton(
                              onPressed: murottalPlayer.togglePlay,
                              icon: Icon(
                                murottalPlayer.playing.value
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_fill,
                                color: primary,
                                size: 64,
                              ),
                              tooltip: murottalPlayer.playing.value
                                  ? 'Jeda'
                                  : 'Putar',
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: murottalPlayer.next,
                            icon: const Icon(Icons.skip_next, size: 40),
                            tooltip: 'Ayat berikutnya',
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => murottalPlayer.seekTo(
                                murottalPlayer.player.position +
                                    const Duration(seconds: 10)),
                            icon: const Icon(Icons.forward_10, size: 32),
                            tooltip: 'Maju 10 detik',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Qari + repeat
                      Center(
                        child: Text(
                          murottalPlayer.qariLabel.isEmpty
                              ? ''
                              : 'Qari: ${murottalPlayer.qariLabel}',
                          style: TextStyle(
                            fontSize: 13,
                            color: mutedTextColor(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ListenableBuilder(
                            listenable: settings.repeatMode,
                            builder: (context, _) {
                              final mode = settings.repeatMode.value;
                              final label = switch (mode) {
                                1 => 'Ulangi Ayat',
                                2 => 'Ulangi Surah',
                                _ => 'Ulangi: Mati',
                              };
                              return FilledButton.tonalIcon(
                                onPressed: murottalPlayer.cycleRepeat,
                                icon: Icon(
                                  mode == 0
                                      ? Icons.repeat_outlined
                                      : Icons.repeat_on_outlined,
                                  size: 18,
                                ),
                                label: Text(label),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionTitle('Pengaturan Murottal'),
                const SizedBox(height: 8),
                ModernCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.highlightAyat,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: settings.setHighlight,
                          title: const Text('Highlight Ayat'),
                          subtitle:
                              const Text('Tandai ayat yang sedang berbunyi'),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.autoScroll,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: settings.setAutoScroll,
                          title: const Text('Auto Scroll'),
                          subtitle: const Text('Gulir otomatis ke ayat aktif'),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<bool>(
                        valueListenable: settings.autoNext,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: settings.setAutoNext,
                          title: const Text('Auto Next'),
                          subtitle:
                              const Text('Lanjut otomatis ke ayat berikutnya'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Audio: cdn.islamic.network (EveryAyah) & audio.qurancdn.com. '
                  'Batas ayat diukur dari durasi berkas aktual, bukan perkiraan.',
                  style: TextStyle(
                    fontSize: 11,
                    color: mutedTextColor(context),
                    height: 1.5,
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
