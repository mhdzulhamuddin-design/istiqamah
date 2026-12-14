import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../ads/banner_iklan.dart';
import 'news_image.dart';
import 'kabar_islam_service.dart';

/// Halaman "Kabar Islam": berita terbaru dari Khazanah Republika.
///
/// Daftarnya dimuat saat halaman dibuka. Kalau jaringan sedang bermasalah,
/// aplikasi tetap menampilkan berita yang sudah pernah tersimpan di perangkat
/// melalui cache SharedPreferences.
class KabarIslamPage extends StatefulWidget {
  const KabarIslamPage({super.key});

  @override
  State<KabarIslamPage> createState() => _KabarIslamPageState();
}

class _KabarIslamPageState extends State<KabarIslamPage> {
  final _service = const KabarIslamService();

  List<BeritaIslam> _berita = const [];
  bool _loading = true;
  bool _dariCache = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat({bool ulang = false}) async {
    setState(() {
      if (!ulang) _loading = true;
      _error = null;
    });
    final result = await _service.load();
    if (!mounted) return;
    setState(() {
      _berita = result.items;
      _dariCache = result.fromCache;
      _error = result.error;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: [
          AppPageHeader(
            eyebrow: 'BERITA & MEDIA',
            title: 'Kabar Islam',
            subtitle: Text(terjemahTeks('Khazanah Republika')),
            icon: Icons.newspaper_rounded,
            actions: [
              IconButton(
                onPressed: _muat,
                tooltip: 'Segarkan',
                color: AppColors.primary,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      );
    }

    if (_berita.isEmpty) {
      return _ErrorState(onCobaLagi: _muat, pesan: _error);
    }

    final pertama = _berita.first;
    final lainnya = _berita.skip(1).toList();

    return RefreshIndicator(
      onRefresh: () => _muat(ulang: true),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          AppSpacing.bottomContentWithSafeArea(context),
        ),
        children: [
          if (_error != null) _noticeCard(_error!, _dariCache),
          _FeaturedBeritaCard(item: pertama, onTap: () => _buka(pertama)),
          const SizedBox(height: 12),
          for (final item in lainnya) ...[
            _BeritaRingkasCard(item: item, onTap: () => _buka(item)),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          const BannerIklan(),
        ],
      ),
    );
  }

  Widget _noticeCard(String pesan, bool dariCache) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.offline_pin_rounded,
            size: 17,
            color: AppColors.goldTua,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              dariCache
                  ? 'Menampilkan berita tersimpan'
                  : 'Gagal menyegarkan berita',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: () => _muat(ulang: true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.goldTua,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Coba lagi',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _buka(BeritaIslam item) async {
    final uri = Uri.tryParse(item.url);
    if (uri == null) return;
    final bolehBuka = await launchUrl(uri);
    if (bolehBuka || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(terjemahTeks('Tidak bisa membuka tautan berita'))),
    );
  }
}

/// Keadaan kosong saat berita tidak dapat dimuat dan cache masih kosong.
class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.onCobaLagi,
    this.pesan,
  });

  final VoidCallback onCobaLagi;
  final String? pesan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.newspaper_rounded,
              size: 46,
              color: AppColors.primary.withValues(alpha: 0.28),
            ),
            const SizedBox(height: 14),
            Text(
              'Berita belum bisa dimuat',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Periksa koneksi internet Anda, lalu coba muat ulang. '
              'Berita yang pernah tersimpan di perangkat akan tetap tampil.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: mutedTextColor(context),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onCobaLagi,
              icon: Icon(Icons.refresh_rounded),
              label: Text(terjemahTeks('Coba lagi')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu berita utama, lebih besar dari kartu-kartu di bawahnya.
class _FeaturedBeritaCard extends StatelessWidget {
  const _FeaturedBeritaCard({
    required this.item,
    required this.onTap,
  });

  final BeritaIslam item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ModernCard(
      radius: 22,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: BeritaImage(imageUrl: item.imageUrl),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SumberDanWaktu(item: item),
                const SizedBox(height: 7),
                Text(
                  item.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.5,
                    height: 1.32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.25,
                    color: scheme.onSurface,
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: mutedTextColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu berita ringkas untuk daftar di bawah kartu utama.
class _BeritaRingkasCard extends StatelessWidget {
  const _BeritaRingkasCard({
    required this.item,
    required this.onTap,
  });

  final BeritaIslam item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ModernCard(
      radius: 18,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 104,
              height: 82,
              child: BeritaImage(imageUrl: item.imageUrl),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _SumberDanWaktu(item: item),
                const SizedBox(height: 5),
                Text(
                  item.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                    color: scheme.onSurface,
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

/// Satu baris kecil berisi sumber dan umur berita.
class _SumberDanWaktu extends StatelessWidget {
  const _SumberDanWaktu({required this.item});

  final BeritaIslam item;

  @override
  Widget build(BuildContext context) {
    final muted = mutedTextColor(context);
    return Row(
      children: [
        Icon(Icons.newspaper_rounded, size: 12, color: muted),
        const SizedBox(width: 5),
        Text(
          item.source,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: muted,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 3,
          height: 3,
          decoration: const BoxDecoration(
            color: Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            _lamaWaktu(item.publishedAt),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              color: muted,
            ),
          ),
        ),
      ],
    );
  }

  String _lamaWaktu(DateTime? waktu) {
    if (waktu == null) return 'baru';
    final selisih = DateTime.now().difference(waktu);
    if (selisih.isNegative || selisih.inMinutes < 1) return 'baru saja';
    if (selisih.inHours < 1) return '${selisih.inMinutes} mnt lalu';
    if (selisih.inDays < 1) return '${selisih.inHours} jam lalu';
    return '${selisih.inDays} hari lalu';
  }
}
