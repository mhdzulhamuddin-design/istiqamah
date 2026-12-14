import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../shared/widgets/modern_card.dart';
import '../../shared/widgets/section_title.dart';
import 'news_image.dart';
import 'kabar_islam_service.dart';

/// Bagian "Kabar Islam" di Beranda: satu berita utama dan beberapa berita
/// ringkas. Kalau jaringan bermasalah, aplikasi menampilkan cache terakhir.
class KabarIslamSection extends StatefulWidget {
  const KabarIslamSection({super.key});

  @override
  State<KabarIslamSection> createState() => _KabarIslamSectionState();
}

class _KabarIslamSectionState extends State<KabarIslamSection> {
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

  Future<void> _muat() async {
    setState(() {
      _loading = true;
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
    if (_loading) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Kabar Islam',
            subtitle: 'Berita terbaru dari Khazanah Republika',
          ),
          SizedBox(height: 12),
          _KabarIslamSkeleton(),
        ],
      );
    }

    if (_berita.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Kabar Islam',
            subtitle: 'Berita terbaru dari Khazanah Republika',
            actionLabel: 'Lihat semua',
            onAction: _bukaHalaman,
          ),
          const SizedBox(height: 12),
          _KabarIslamError(onCobaLagi: _muat),
        ],
      );
    }

    final utama = _berita.first;
    final lainnya = _berita.skip(1).take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'Kabar Islam',
          subtitle: 'Berita terbaru dari Khazanah Republika',
          actionLabel: 'Lihat semua',
          onAction: _bukaHalaman,
        ),
        if (_dariCache && _error != null) const SizedBox(height: 10),
        if (_dariCache && _error != null) _noticeOffline(),
        const SizedBox(height: 12),
        _FeaturedBerita(item: utama, onTap: () => _buka(utama)),
        const SizedBox(height: 12),
        if (lainnya.isNotEmpty) _BarisBerita(items: lainnya, onTap: _buka),
      ],
    );
  }

  Widget _noticeOffline() {
    final muted = mutedTextColor(context);
    return Row(
      children: [
        Icon(Icons.offline_pin_rounded, size: 13, color: muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Menampilkan berita tersimpan',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: muted),
          ),
        ),
        TextButton(
          onPressed: _muat,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 28),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Coba lagi',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  void _bukaHalaman() => context.push('/kabar-islam');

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

/// Kerangka saat berita dimuat.
class _KabarIslamSkeleton extends StatelessWidget {
  const _KabarIslamSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ModernCard(
      radius: 22,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 120,
                  height: 10,
                  decoration: BoxDecoration(
                    color:
                        scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 18,
                  decoration: BoxDecoration(
                    color:
                        scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(4),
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

/// Keadaan error saat cache kosong dan jaringan bermasalah.
class _KabarIslamError extends StatelessWidget {
  const _KabarIslamError({
    required this.onCobaLagi,
  });

  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.newspaper_rounded,
            size: 36,
            color: AppColors.primary.withValues(alpha: 0.28),
          ),
          const SizedBox(height: 10),
          Text(
            'Berita belum bisa dimuat',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Periksa koneksi internet Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: mutedTextColor(context),
            ),
          ),
          SizedBox(height: 12),
          TextButton(
            onPressed: onCobaLagi,
            child: Text(terjemahTeks('Coba lagi')),
          ),
        ],
      ),
    );
  }
}

/// Kartu utama, mirip kartu produksi di Beranda/Kajian Live.
class _FeaturedBerita extends StatelessWidget {
  const _FeaturedBerita({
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
                const SizedBox(height: 6),
                Text(
                  item.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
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

/// Baris kartu ringkas, mirip baris "Video" di section kajian.
class _BarisBerita extends StatelessWidget {
  const _BarisBerita({
    required this.items,
    required this.onTap,
  });

  final List<BeritaIslam> items;
  final ValueChanged<BeritaIslam> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 158,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onTap(item),
                    borderRadius: BorderRadius.circular(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: BeritaImage(imageUrl: item.imageUrl),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.source} Ã‚· ${_lamaWaktu(item.publishedAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: mutedTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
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

/// Baris kecil berisi sumber dan umur berita.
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
        Text(item.source,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: muted,
            )),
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
            style: TextStyle(fontSize: 10.5, color: muted),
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
