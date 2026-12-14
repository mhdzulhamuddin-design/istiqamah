import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/qari_catalog.dart';
import '../../../core/settings_provider.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../quran/murottal_download.dart';
import '../providers/audio_settings_provider.dart';
import '../providers/murottal_player.dart';

/// Halaman Pengaturan Murottal (Sinkronisasi, Unduhan, Qari, Kualitas)
class AudioSettingsPage extends StatefulWidget {
  const AudioSettingsPage({super.key});

  @override
  State<AudioSettingsPage> createState() => _AudioSettingsPageState();
}

class _AudioSettingsPageState extends State<AudioSettingsPage> {
  final SettingsProvider _settings = SettingsProvider();
  final AudioSettingsProvider _audioSettings = AudioSettingsProvider();
  bool _loading = true;
  int _totalDownloadSize = 0;
  List<int> _downloadedSurahs = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final size = await MurottalDownload.totalBytes();
    final surahs = await MurottalDownload.downloadedSurahIds();
    if (mounted) {
      setState(() {
        _totalDownloadSize = size;
        _downloadedSurahs = surahs;
        _loading = false;
      });
    }
  }

  String _formatSize(int bytes) => MurottalDownload.formatBytes(bytes);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: pageBackgroundColor(context),
        body: const Column(
          children: [
            AppPageHeader(
              icon: Icons.headphones_rounded,
              eyebrow: 'Audio Al-Qur\u2019an',
              title: 'Pengaturan Murottal',
            ),
            Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          const AppPageHeader(
            icon: Icons.headphones_rounded,
            eyebrow: 'Audio Al-Qur\u2019an',
            title: 'Pengaturan Murottal',
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                AppSpacing.bottomContentWithSafeArea(context),
              ),
              children: [
                // ===== SINKRONISASI AYAT =====
                const SectionTitle('Sinkronisasi Ayat'),
                const SizedBox(height: 8),
                ModernCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ValueListenableBuilder<bool>(
                        valueListenable: _audioSettings.highlightAyat,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: _audioSettings.setHighlight,
                          title: Text(terjemahTeks('Highlight Ayat')),
                          subtitle: const Text(
                              'Tandai ayat yang sedang berbunyi dengan warna aksen'),
                          secondary: Icon(Icons.highlight,
                              color: accentColorOnSurface(context)),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<bool>(
                        valueListenable: _audioSettings.autoScroll,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: _audioSettings.setAutoScroll,
                          title: Text(terjemahTeks('Auto Scroll')),
                          subtitle: const Text(
                              'Gulir otomatis ke ayat aktif saat audio diputar'),
                          secondary: Icon(Icons.vertical_align_bottom,
                              color: accentColorOnSurface(context)),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<bool>(
                        valueListenable: _audioSettings.autoNext,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: _audioSettings.setAutoNext,
                          title: Text(terjemahTeks('Auto Next')),
                          subtitle: const Text(
                              'Lanjut otomatis ke ayat/surah berikutnya'),
                          secondary: Icon(Icons.skip_next,
                              color: accentColorOnSurface(context)),
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<int>(
                        valueListenable: _audioSettings.repeatMode,
                        builder: (context, mode, _) {
                          final labels = [
                            'Mati',
                            'Ulangi Ayat',
                            'Ulangi Surah'
                          ];
                          return ListTile(
                            leading: Icon(
                              mode == 0
                                  ? Icons.repeat_outlined
                                  : Icons.repeat_on_outlined,
                              color: accentColorOnSurface(context),
                            ),
                            title: Text(terjemahTeks('Mode Ulang')),
                            subtitle: Text(labels[mode]),
                            trailing: FilledButton.tonal(
                              onPressed: murottalPlayer.cycleRepeat,
                              child: Text(terjemahTeks('Ubah')),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ===== QARI & KUALITAS =====
                const SectionTitle('Qari & Kualitas Audio'),
                const SizedBox(height: 8),
                ModernCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ValueListenableBuilder<String>(
                        valueListenable: _settings.selectedQari,
                        builder: (context, qari, _) => ListTile(
                          leading: Icon(Icons.person,
                              color: accentColorOnSurface(context)),
                          title: Text(terjemahTeks('Qari (Pembaca)')),
                          subtitle: Text(qari),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _showQariDialog,
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<String>(
                        valueListenable: _settings.audioQuality,
                        builder: (context, quality, _) => ListTile(
                          leading: Icon(Icons.high_quality,
                              color: accentColorOnSurface(context)),
                          title: Text(terjemahTeks('Kualitas Audio')),
                          subtitle: Text(terjemahTeks('$quality kbps')),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _showQualityDialog,
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ValueListenableBuilder<bool>(
                        valueListenable: _settings.backgroundPlayer,
                        builder: (context, v, _) => SwitchListTile(
                          value: v,
                          onChanged: _settings.setBackgroundPlayer,
                          title: Text(terjemahTeks('Background Playback')),
                          subtitle: const Text(
                              'Audio tetap jalan saat aplikasi diminimasi'),
                          secondary: Icon(Icons.picture_in_picture_alt,
                              color: accentColorOnSurface(context)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ===== UNDUHAN OFFLINE =====
                const SectionTitle('Unduhan Offline'),
                const SizedBox(height: 8),
                ModernCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: accentColorOnSurface(context)
                              .withValues(alpha: 0.1),
                          child: Icon(Icons.storage,
                              color: accentColorOnSurface(context)),
                        ),
                        title: Text(terjemahTeks('Total Ukuran Unduhan')),
                        subtitle: Text(_formatSize(_totalDownloadSize)),
                        trailing: Text(
                            terjemahTeks('${_downloadedSurahs.length} Surah')),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: accentColorOnSurface(context)
                              .withValues(alpha: 0.1),
                          child: Icon(Icons.folder_open,
                              color: accentColorOnSurface(context)),
                        ),
                        title: Text(terjemahTeks('Kelola Unduhan')),
                        subtitle: const Text(
                            'Lihat, putar, atau hapus surah yang terunduh'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/audio-downloads'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red.withValues(alpha: 0.1),
                          child: Icon(Icons.delete_sweep, color: Colors.red),
                        ),
                        title: Text(terjemahTeks('Hapus Semua Unduhan')),
                        subtitle: Text(terjemahTeks(
                            'Bersihkan semua file audio murottal')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _confirmDeleteAll,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ===== STATUS SINKRONISASI SAAT INI =====
                const SectionTitle('Status Sinkronisasi Saat Ini'),
                const SizedBox(height: 8),
                ModernCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListenableBuilder(
                          listenable: Listenable.merge([
                            murottalPlayer.hasContent,
                            murottalPlayer.syncReady,
                            murottalPlayer.currentAyah,
                          ]),
                          builder: (context, _) {
                            if (!murottalPlayer.hasContent.value) {
                              return const Text(
                                'Tidak ada audio yang dimuat. Buka halaman baca Quran dan putar murottal.',
                                style: TextStyle(fontSize: 14),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Surah: ${murottalPlayer.surahName}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(
                                    'Ayat Aktif: ${murottalPlayer.currentAyah.value ?? '-'}'),
                                const SizedBox(height: 4),
                                Text(
                                    'Qari: ${murottalPlayer.qariLabel} (${murottalPlayer.bitrate} kbps)'),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      murottalPlayer.syncReady.value
                                          ? Icons.check_circle
                                          : Icons.warning_amber,
                                      color: murottalPlayer.syncReady.value
                                          ? Colors.green
                                          : Colors.orange,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      murottalPlayer.syncReady.value
                                          ? 'Sinkronisasi ayat AKTIF (presisi milidetik)'
                                          : 'Sinkronisasi ayat TIDAK TERSEDIA untuk audio ini',
                                      style: TextStyle(
                                        color: murottalPlayer.syncReady.value
                                            ? Colors.green
                                            : Colors.orange,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                if (murottalPlayer.timeline != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                      'Total ayat terukur: ${murottalPlayer.timeline!.verses.length}'),
                                  Text(
                                      'Durasi total: ${_formatDuration(murottalPlayer.timeline!.totalMs)}'),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ===== SMART CONTINUE =====
                const SectionTitle('Smart Continue Reading'),
                const SizedBox(height: 8),
                ModernCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aplikasi menyimpan posisi terakhir secara otomatis:',
                          style: TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        _infoRow(Icons.menu_book, 'Lanjutkan Membaca',
                            'Posisi ayat terakhir yang dibaca'),
                        _infoRow(Icons.headphones, 'Lanjutkan Murottal',
                            'Surah, ayat, & posisi audio terakhir'),
                        const SizedBox(height: 12),
                        Text(
                          'Data tersimpan lokal dan tersedia offline.',
                          style: TextStyle(
                              fontSize: 12, color: mutedTextColor(context)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String subtitle) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: accentColorOnSurface(context)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(
                    subtitle,
                    style:
                        TextStyle(fontSize: 12, color: mutedTextColor(context)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  String _formatDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    if (h > 0) return '${h}h ${m}m ${sec}s';
    return '${m}m ${sec}s';
  }

  void _showQariDialog() {
    final qaris = [for (final qari in qariCatalog) qari.label];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Pilih Qari',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final q in qaris)
              ValueListenableBuilder<String>(
                valueListenable: _settings.selectedQari,
                builder: (context, selected, _) => ListTile(
                  title: Text(q),
                  trailing: selected == q
                      ? Icon(Icons.check_circle,
                          color: accentColorOnSurface(context))
                      : null,
                  onTap: () {
                    _settings.setSelectedQari(q);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showQualityDialog() {
    const qualities = ['Standar', 'Tinggi', 'Sangat Tinggi'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Pilih Kualitas Audio',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            for (final q in qualities)
              ValueListenableBuilder<String>(
                valueListenable: _settings.audioQuality,
                builder: (context, selected, _) => ListTile(
                  title: Text(q),
                  trailing: selected == q
                      ? Icon(Icons.check_circle,
                          color: accentColorOnSurface(context))
                      : null,
                  onTap: () {
                    _settings.setAudioQuality(q);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text(terjemahTeks('Hapus Semua Unduhan?')),
        content: const Text(
            'Semua file audio murottal akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(terjemahTeks('Batal'))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(terjemahTeks('Hapus Semua')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await MurottalDownload.deleteAll();
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(terjemahTeks('Semua unduhan dihapus'))),
        );
      }
    }
  }
}
