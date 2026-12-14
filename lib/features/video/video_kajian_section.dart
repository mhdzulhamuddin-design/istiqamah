import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../app/theme.dart';
import '../../shared/widgets/modern_card.dart';
import 'cached_thumbnail.dart';
import 'kajian_feed_service.dart';

/// Satu video kajian yang sudah diverifikasi exists di YouTube (via oEmbed).
class KajianVideo {
  const KajianVideo({
    required this.id,
    required this.title,
    required this.channel,
    required this.category,
    this.published,
  });

  /// ID video YouTube (bagian `v=` pada URL).
  final String id;
  final String title;
  final String channel;

  /// Salah satu nilai dalam [kategoriKajianVideo] (tanpa "Semua").
  final String category;

  /// Waktu tayang. Diisi untuk video yang diambil otomatis dari RSS YouTube.
  final DateTime? published;

  String get thumbnail => 'https://i.ytimg.com/vi/$id/hqdefault.jpg';

  /// Judul tanpa awalan "LIVE"/"[LIVE]" supaya tidak ada tanda live yang
  /// tampil di kartu maupun daftar.
  String get judulTampil {
    final bersih = title.replaceFirst(
      RegExp(r'^\s*\[?live\]?\s*[|:\-]?\s*', caseSensitive: false),
      '',
    );
    return bersih.trim().isEmpty ? title : bersih.trim();
  }

  /// URL thumbnail yang sudah pernah gagal dimuat, untuk sesi ini saja.
  ///
  /// Tanpa daftar ini, thumbnail yang gagal akan dicoba lagi setiap kali
  /// seksi dibangun ulang. Di daftar yang sedang berjalan ada belasan video,
  /// jadi satu kali gagal sudah berarti belasan permintaan jaringan sia-sia
  /// setiap kali pengguna menggulir halaman. Produksi ulang yang sama sudah
  /// muncul di log sebagai "Connection closed before full header was
  /// received" untuk setiap video.
  ///
  /// Sengaja static dan tidak disimpan ke penyimpanan: kalau koneksi user
  /// membaik, aplikasi yang baru dibuka akan mencoba lagi. Tidak ada yang
  /// hilang kalau tidak ada daftar ini.
  static final Set<String> _thumbnailGagal = <String>{};

  /// True kalau thumbnail ini sudah diketahui gagal, jadi tidak perlu
  /// attempting request baru.
  static bool thumbnailGagal(String url) => _thumbnailGagal.contains(url);

  /// Mencatat kegagalan agar tidak dicoba lagi di sesi yang sama.
  static void tandaiGagal(String url) => _thumbnailGagal.add(url);
}

/// Daftar video yang dipakai Beranda dan lembar "Semua Video Kajian".
const List<KajianVideo> daftarKajianVideo = [
  KajianVideo(
    id: 'h6F9h_VnKZ4',
    title: 'LIVE | Kesehatan Mental dalam Islam',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'nWkG1EsT3-w',
    title: 'Jangan Ajari Allah Cara Membalas',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'eIjngzAzaXs',
    title: '[LIVE] Memahami Islam, Iman dan Ihsan',
    channel: 'Adi Hidayat Official',
    category: 'UAH',
  ),
  KajianVideo(
    id: 'Ss20ERgCqBg',
    title: '[LIVE] Kajian Hadits Arbain',
    channel: 'Adi Hidayat Official',
    category: 'UAH',
  ),
  KajianVideo(
    id: 'uUsJQutYuAU',
    title: 'Serial Fikih Eps 2: Tata Cara Sholat',
    channel: 'Adi Hidayat Official',
    category: 'Fikih',
  ),
  KajianVideo(
    id: 'jaj2RC9Gsk8',
    title: 'Mengejar Prioritas dari Cinta',
    channel: 'Hanan Attaki',
    category: 'Hanan Attaki',
  ),
  KajianVideo(
    id: 'TITg5ViOcjg',
    title: 'Kajian Bersama Ustadz Hanan Attaki',
    channel: 'Kominfo Kutim',
    category: 'Hanan Attaki',
  ),
  KajianVideo(
    id: 'MbVisPmWOB8',
    title: 'Dekat dengan Allah!',
    channel: 'Masih Lurus',
    category: 'Khalid Basalamah',
  ),
  KajianVideo(
    id: 'UDorF9V_Ksw',
    title: 'Tafsir Ad-Dhuha #1: Muqodimah',
    channel: 'Yufid.TV',
    category: 'Tafsir',
  ),
  KajianVideo(
    id: 'YSvhF4grxxA',
    title: 'Tafsir Al-Buruj: Mukadimah',
    channel: 'Yufid.TV',
    category: 'Tafsir',
  ),
  KajianVideo(
    id: '6p3uYs-k0hs',
    title: 'Fiqih Sirah #2: Kenapa Belajar Sirah Nabi',
    channel: 'Yufid.TV',
    category: 'Sirah',
  ),
  KajianVideo(
    id: 'ixSGap9FTKY',
    title: 'Sirah #3: Ka\u2019bah & Perintah Haji',
    channel: 'Khalid Basalamah Official',
    category: 'Sirah',
  ),
  KajianVideo(
    id: 'qFlsNbQysBU',
    title: 'Berbuat Baiklah',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'KPLySEna29o',
    title: 'Wahai Suami, Jaga Istri dan Anak dari Api Neraka',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'dagJOrU7seg',
    title: 'LIVE | Ngaji Kitab Riyadhusshalihin 196',
    channel: 'Ustadz Abdul Somad Official',
    category: 'Kitab',
  ),
  KajianVideo(
    id: '-grspYwJplw',
    title: "LIVE | Bedah Buku Ushul Bida' - Milad Muhammadiyah ke 114",
    channel: 'Ustadz Abdul Somad Official',
    category: 'Kitab',
  ),
  KajianVideo(
    id: 'Hr5Evezi63Q',
    title:
        'LIVE | Mengapa Yang Taat Sering Diuji, Yang Maksiat Justru Bergelimangan',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'PN5V-ZD_5bM',
    title: 'Jadikan Masjid Tempat Ternyaman',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'zs7s8rFCxOY',
    title: '4 Sebab Orang Berani Mati',
    channel: 'Ustadz Abdul Somad Official',
    category: 'Tabligh',
  ),
  KajianVideo(
    id: 'mRi-T2ob9jY',
    title: 'Berkah Turunnya Hujan',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: '8wDbxpte6Os',
    title: 'Tabligh Akbar Kadin Palu Sulawesi Tengah',
    channel: 'Ustadz Abdul Somad Official',
    category: 'Tabligh',
  ),
  KajianVideo(
    id: 'O1zaCSz6J7o',
    title: 'Tabligh Akbar MAN 2 Palu Sulawesi Tengah',
    channel: 'Ustadz Abdul Somad Official',
    category: 'Tabligh',
  ),
  KajianVideo(
    id: 'fR62E3dnjBo',
    title: 'Jaga Santri, Pertahankan Pesantren',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
  KajianVideo(
    id: 'rHdswf6jCwA',
    title: 'Legasi Kesultanan dan Pemerkasaan Islam di Alam Melayu',
    channel: 'Ustadz Abdul Somad Official',
    category: 'UAS',
  ),
];

/// Sumber video bersama untuk Beranda dan halaman Kajian.
///
/// Video dari RSS YouTube disimpan di [terbaru]; [daftar] menggabungkannya
/// dengan daftar statis. Karena kedua halaman membaca sumber yang sama,
/// video yang tampil di keduanya selalu identik.
class KajianVideoSource {
  KajianVideoSource._();

  static final ValueNotifier<List<KajianVideo>> terbaru =
      ValueNotifier<List<KajianVideo>>(const <KajianVideo>[]);

  static List<KajianVideo> get daftar {
    final hasil = <KajianVideo>[
      ...terbaru.value,
      ...daftarKajianVideo,
    ];
    final dilihat = <String>{};
    return hasil.where((video) => dilihat.add(video.id)).toList();
  }
}

/// Kategori yang tersedia di lembar "Semua Video Kajian".
const List<String> kategoriKajianVideo = [
  'Semua',
  'UAS',
  'UAH',
  'Hanan Attaki',
  'Khalid Basalamah',
  'Tafsir',
  'Sirah',
  'Fikih',
  'Kitab',
  'Tabligh',
];

/// Bagian kajian di Beranda: satu kartu utama "Kajian Live" dan satu baris
/// video horizontal. Video diputar langsung di aplikasi tanpa keluar ke
/// YouTube. Butuh internet untuk streaming dan thumbnail.
class VideoKajianSection extends StatefulWidget {
  const VideoKajianSection({super.key});

  @override
  State<VideoKajianSection> createState() => _VideoKajianSectionState();
}

class _VideoKajianSectionState extends State<VideoKajianSection> {
  KajianVideo _featured = KajianVideoSource.daftar.first;
  String? _playingId;
  YoutubePlayerController? _controller;
  final GlobalKey _featuredKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Sumber yang sama dengan halaman Kajian: begitu RSS selesai dimuat,
    // kartu utama dan baris video ikut berisi video yang sama.
    KajianVideoSource.terbaru.addListener(_onSumberBerubah);
    KajianFeedService.instance.muat().then((_) {
      if (!mounted) return;
      _onSumberBerubah();
    }).catchError((_) {});
  }

  void _onSumberBerubah() {
    if (!mounted) return;
    setState(() {
      if (_playingId == null) {
        _featured = KajianVideoSource.daftar.first;
      }
    });
  }

  @override
  void dispose() {
    KajianVideoSource.terbaru.removeListener(_onSumberBerubah);
    _controller?.dispose();
    super.dispose();
  }

  void _play(KajianVideo video, {bool scroll = false}) {
    _controller?.dispose();
    _controller = YoutubePlayerController(
      initialVideoId: video.id,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
      ),
    );
    setState(() {
      _featured = video;
      _playingId = video.id;
    });
    if (!scroll) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _featuredKey.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    });
  }

  void _stop() {
    _controller?.dispose();
    _controller = null;
    if (_playingId != null) setState(() => _playingId = null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judulSeksi(context, 'Kajian'),
        const SizedBox(height: 12),
        _kartuUtama(context),
        const SizedBox(height: 22),
        _judulSeksi(
          context,
          'Video',
          aksiLabel: 'Lihat semua',
          onAksi: _bukaSemuaVideo,
        ),
        const SizedBox(height: 12),
        _barisVideo(context),
      ],
    );
  }

  Widget _judulSeksi(
    BuildContext context,
    String title, {
    String? aksiLabel,
    VoidCallback? onAksi,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.25,
              color: scheme.onSurface,
            ),
          ),
        ),
        if (aksiLabel != null)
          TextButton(
            onPressed: onAksi,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              aksiLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _kartuUtama(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = mutedTextColor(context);
    final playing = _playingId == _featured.id && _controller != null;

    return Container(
      key: _featuredKey,
      child: ModernCard(
        padding: EdgeInsets.zero,
        radius: 22,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: SizedBox(
                height: 190,
                child: playing
                    ? YoutubePlayer(
                        controller: _controller!,
                        showVideoProgressIndicator: true,
                        progressIndicatorColor: AppColors.primary,
                      )
                    : _thumbnailUtama(context, _featured),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _featured.judulTampil,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      height: 1.3,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.smart_display_rounded,
                        size: 13,
                        color: muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${_featured.channel} • YouTube',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: muted,
                          ),
                        ),
                      ),
                      if (playing)
                        IconButton(
                          onPressed: _stop,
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

  Widget _thumbnailUtama(BuildContext context, KajianVideo video) {
    return Material(
      color: Colors.black,
      child: InkWell(
        onTap: () => _play(video),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _gambarKajian(video),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.30),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.18),
                  ],
                  stops: const [0, 0.42, 1],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _badgeKonten(
                strings(context).terjemah('KAJIAN'),
                AppColors.primary,
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: _badgePlatform(),
            ),
            Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Badge kecil di kiri atas thumbnail. Semua video memakai badge KAJIAN;
  /// tidak ada lagi penanda LIVE.
  Widget _badgeKonten(String label, Color warna) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.circle, size: 5, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );

  Widget _badgePlatform() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.52),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.smart_display_rounded,
              size: 11,
              color: Colors.white70,
            ),
            SizedBox(width: 4),
            Text(
              'YouTube',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                height: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Widget _barisVideo(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final video in KajianVideoSource.daftar)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _kartuVideo(context, video),
            ),
        ],
      ),
    );
  }

  Widget _kartuVideo(BuildContext context, KajianVideo video) {
    final scheme = Theme.of(context).colorScheme;
    final muted = mutedTextColor(context);
    return SizedBox(
      width: 158,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _play(video, scroll: true),
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _gambarKajian(video),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.24),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                video.judulTampil,
                maxLines: 2,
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
                video.channel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Lihat semua" menuju halaman Kajian penuh supaya daftar video di
  /// Beranda dan halaman tersebut benar-benar sama dan tidak ada lembar
  /// tersembunyi yang berisi daftar kedua.
  void _bukaSemuaVideo() => context.push('/kajian');
}

/// Thumbnail bersama untuk kartu utama, baris video, dan lembar semua video.
Widget _gambarKajian(KajianVideo video) {
  if (KajianVideo.thumbnailGagal(video.thumbnail)) {
    return const _ThumbnailGagal();
  }
  return CachedThumbnail(
    url: video.thumbnail,
  );
}

class _ThumbnailGagal extends StatelessWidget {
  const _ThumbnailGagal();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark,
            Color.alphaBlend(
              AppColors.primary.withValues(alpha: 0.55),
              AppColors.primaryDark,
            ),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.video_library_rounded,
          color: Colors.white.withValues(alpha: 0.18),
          size: 42,
        ),
      ),
    );
  }
}
