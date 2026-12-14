import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import '../../../core/qari_catalog.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../quran/murottal_download.dart';
import '../../ads/banner_iklan.dart';

/// Halaman Kelola Unduhan Murottal Offline
class AudioDownloadsPage extends StatefulWidget {
  const AudioDownloadsPage({super.key});

  @override
  State<AudioDownloadsPage> createState() => _AudioDownloadsPageState();
}

class _AudioDownloadsPageState extends State<AudioDownloadsPage> {
  bool _loading = true;
  List<_DownloadItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadDownloads();
  }

  Future<void> _loadDownloads() async {
    final surahIds = await MurottalDownload.downloadedSurahIds();
    final items = <_DownloadItem>[];
    for (final id in surahIds) {
      final variant = await MurottalDownload.downloadedVariant(id);
      if (variant != null) {
        // Pakai data varian itu langsung
        items.add(_DownloadItem(
          surahId: id,
          qari: variant['qari'] as String,
          bitrate: variant['bitrate'] as int,
          count: variant['count'] as int,
          date: DateTime.tryParse(variant['at'] as String? ?? '') ??
              DateTime.now(),
        ));
      }
    }
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.download_rounded,
            eyebrow: 'Murottal Offline',
            title: 'Kelola Unduhan',
            actions: [
              if (!_loading && _items.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded),
                  onPressed: _confirmDeleteAll,
                  tooltip: 'Hapus Semua',
                ),
            ],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? _emptyState(context)
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          8,
                          16,
                          AppSpacing.bottomContentWithSafeArea(context),
                        ),
                        // +1 untuk banner di akhir daftar unduhan.
                        itemCount: _items.length + 1,
                        itemBuilder: (context, index) {
                          if (index == _items.length) {
                            return const BannerIklan();
                          }
                          return _buildItem(_items[index]);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ModernCard(
            radius: 22,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.folder_off_rounded,
                    size: 30,
                    color: accentColorOnSurface(context),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Belum ada unduhan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Buka halaman baca Quran dan tekan ikon unduh '
                  'pada surah yang diinginkan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: mutedTextColor(context),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.go('/quran'),
                  icon: Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(terjemahTeks('Buka Daftar Surah')),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildItem(_DownloadItem item) {
    final qariName = _qariDisplayName(item.qari);
    final primary = accentColorOnSurface(context);
    return ModernCard(
      radius: 20,
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: primary,
        collapsedIconColor: mutedTextColor(context),
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.12),
            ),
          ),
          child: Text(
            '${item.surahId}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: primary,
              fontSize: 14,
            ),
          ),
        ),
        title: Text(
          'Surah ${item.surahId} (${item.count} Ayat)',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              '$qariName • ${item.bitrate} kbps',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Diunduh: ${_formatDate(item.date)}',
              style: TextStyle(
                fontSize: 10.5,
                color: mutedTextColor(context),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.play_circle_fill_rounded, color: primary),
              onPressed: () => _playSurah(item),
              tooltip: 'Putar Surah',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Colors.redAccent),
              onPressed: () => _confirmDelete(item),
              tooltip: 'Hapus',
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _playSurah(item),
                    icon: Icon(Icons.play_arrow_rounded, size: 18),
                    label: Text(terjemahTeks('Putar dari Awal')),
                    style: OutlinedButton.styleFrom(foregroundColor: primary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDelete(item),
                    icon: Icon(Icons.delete_rounded, size: 18),
                    label: Text(terjemahTeks('Hapus')),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _qariDisplayName(String qariId) => qariById(qariId)?.label ?? qariId;

  String _formatDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _playSurah(_DownloadItem item) async {
    // Pindah ke halaman baca dan mulai putar
    context.push('/quran/${item.surahId}?play=1');
  }

  void _confirmDelete(_DownloadItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text(terjemahTeks('Hapus Surah ${item.surahId}?')),
        content: Text(
            'Akan menghapus ${item.count} file audio (${_qariDisplayName(item.qari)}, ${item.bitrate} kbps).'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(terjemahTeks('Batal'))),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(terjemahTeks('Hapus')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await MurottalDownload.deleteSurah(item.surahId);
      _loadDownloads();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(terjemahTeks('Surah ${item.surahId} dihapus'))),
        );
      }
    }
  }

  void _confirmDeleteAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: Text(terjemahTeks('Hapus Semua Unduhan?')),
        content: Text(
            terjemahTeks('Semua file audio murottal akan dihapus permanen.')),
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
      _loadDownloads();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(terjemahTeks('Semua unduhan dihapus'))),
        );
      }
    }
  }
}

class _DownloadItem {
  final int surahId;
  final String qari;
  final int bitrate;
  final int count;
  final DateTime date;

  _DownloadItem({
    required this.surahId,
    required this.qari,
    required this.bitrate,
    required this.count,
    required this.date,
  });
}
