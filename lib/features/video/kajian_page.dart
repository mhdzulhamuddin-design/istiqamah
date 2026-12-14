import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../app/theme.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../ads/banner_iklan.dart';
import 'cached_thumbnail.dart';
import 'kajian_feed_service.dart';
import 'video_kajian_section.dart';

/// Halaman penuh untuk menjelajahi seluruh kajian/ceramah.
///
/// Beranda sengaja tetap memiliki seksi ringkas [VideoKajianSection]. Halaman
/// ini adalah tempat ketika pengguna ingin melihat *semua* ceramah tanpa
/// harus membuka lembar (bottom sheet) dari seksi tersebut.
class KajianPage extends StatefulWidget {
  /// [muatTerbaru] bisa dimatikan untuk pratinjau/golden agar tidak bergantung
  /// pada jaringan. Di aplikasi nilai ini selalu true.
  const KajianPage({super.key, this.muatTerbaru = true});

  final bool muatTerbaru;

  @override
  State<KajianPage> createState() => _KajianPageState();
}

class _KajianPageState extends State<KajianPage> {
  String _kategori = kategoriKajianVideo.first;
  String? _playingId;
  YoutubePlayerController? _controller;
  Timer? _pembaruanOtomatis;
  @override
  void initState() {
    super.initState();
    KajianVideoSource.terbaru.addListener(_onSumberBerubah);
    if (!widget.muatTerbaru) return;
    _muatTerbaru();
    // Video baru bisa muncul kapan saja. Selama halaman dibuka, periksa
    // ulang secara berkala tanpa perlu pengguna menekan tombol.
    _pembaruanOtomatis = Timer.periodic(
      const Duration(minutes: 15),
      (_) => _muatTerbaru(),
    );
  }

  void _onSumberBerubah() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    KajianVideoSource.terbaru.removeListener(_onSumberBerubah);
    _pembaruanOtomatis?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _muatTerbaru({bool paksa = false}) async {
    await KajianFeedService.instance.muat(paksa: paksa);
  }

  /// Daftar yang sedang ditampilkan sesuai filter kategori aktif.
  List<KajianVideo> get _tersaring => _kategori == 'Semua'
      ? KajianVideoSource.daftar
      : KajianVideoSource.daftar.where((v) => v.category == _kategori).toList();

  void _pilihKategori(String kategori) {
    // Ganti filter berarti kartu lama bisa hilang. Hentikan dulu supaya
    // audio tidak terus berjalan dari video yang sudah tidak terlihat.
    _controller?.dispose();
    _controller = null;
    _playingId = null;
    setState(() => _kategori = kategori);
  }

  void _putar(KajianVideo video) {
    _controller?.dispose();
    _controller = YoutubePlayerController(
      initialVideoId: video.id,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
      ),
    );
    setState(() => _playingId = video.id);
  }

  void _hentikan() {
    _controller?.dispose();
    _controller = null;
    if (_playingId != null) setState(() => _playingId = null);
  }

  @override
  Widget build(BuildContext context) {
    final videos = _tersaring;

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.video_library_rounded,
            eyebrow:
                '${KajianVideoSource.daftar.length} ${strings(context).ceramahTersedia}',
            title: strings(context).kajianPage,
            subtitle: Text(strings(context).kajianSub),
          ),
          _buildFilterBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _muatTerbaru(paksa: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  AppSpacing.bottomContent,
                ),
                children: [
                  for (final video in videos) _buildKartu(context, video),
                  const SizedBox(height: 4),
                  // Iklan di akhir daftar, bukan di antara kartu kajian.
                  const BannerIklan(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  /// Baris filter kategori, bisa digeser horizontal.
  Widget _buildFilterBar() => SizedBox(
        height: 56,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: kategoriKajianVideo.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final kategori = kategoriKajianVideo[index];
            return ChoiceChip(
              label: Text(strings(context).terjemah(kategori)),
              selected: _kategori == kategori,
              onSelected: (_) => _pilihKategori(kategori),
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
            );
          },
        ),
      );

  Widget _buildKartu(BuildContext context, KajianVideo video) {
    final scheme = Theme.of(context).colorScheme;
    final muted = mutedTextColor(context);
    final playing = _playingId == video.id && _controller != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ModernCard(
        padding: EdgeInsets.zero,
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 180,
                child: playing
                    ? YoutubePlayer(
                        controller: _controller!,
                        showVideoProgressIndicator: true,
                        progressIndicatorColor: AppColors.primary,
                      )
                    : Material(
                        color: Colors.black,
                        child: InkWell(
                          onTap: () => _putar(video),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _thumbnail(video),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.28),
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.20),
                                    ],
                                    stops: const [0, 0.45, 1],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
                                child: _badge(
                                  video.category,
                                  AppColors.primary,
                                ),
                              ),
                              Center(
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.94),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.18,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.play_arrow_rounded,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.judulTampil,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.smart_display_rounded, size: 13, color: muted),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${video.channel} • YouTube',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: muted),
                        ),
                      ),
                      if (!playing)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accentColorOnSurface(context).withValues(
                              alpha: 0.10,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text(
                            video.category,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: accentColorOnSurface(context),
                            ),
                          ),
                        )
                      else
                        IconButton(
                          onPressed: _hentikan,
                          tooltip: 'Tutup video',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 28,
                            height: 28,
                          ),
                          iconSize: 18,
                          color: muted,
                          icon: const Icon(Icons.close_rounded),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbnail(KajianVideo video) {
    if (KajianVideo.thumbnailGagal(video.thumbnail)) {
      return const CachedThumbnailPlaceholder();
    }
    return CachedThumbnail(url: video.thumbnail);
  }

  Widget _badge(String label, Color warna) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
      );
}
