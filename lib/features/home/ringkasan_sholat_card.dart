import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/widgets/modern_card.dart';
import 'sholat_berikutnya.dart';

/// Satu aksi cepat yang tampil di dalam kartu ringkasan beranda.
class AksiCepatBeranda {
  const AksiCepatBeranda({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// Kartu putih yang melayang di bawah header hijau beranda.
///
/// Isinya dua informasi yang paling sering dilihat saat membuka aplikasi
/// (sholat berikutnya dan lokasi), lalu pintasan utama. Kartu menghitung
/// ulang waktu sholat setiap detik supaya hitungan mundurnya hidup, tanpa
/// menunggu rebuild halaman.
class RingkasanSholatCard extends StatefulWidget {
  const RingkasanSholatCard({
    super.key,
    required this.times,
    this.now,
    required this.lokasi,
    required this.zonaWaktu,
    required this.onTapSholat,
    required this.onTapLokasi,
    this.aksi = const [],
    this.aksiWidget,
  });

  /// Map waktu sholat hari ini, misalnya `{"Subuh": "04:40", ...}`.
  final Map<String, String> times;

  /// Dipakai untuk pratinjau/pengujian supaya hasilnya selalu sama. Bila
  /// null, kartu memakai waktu perangkat dan menghitung setiap detik.
  final DateTime? now;

  /// Nama kota/kabupaten yang dipilih pengguna.
  final String lokasi;

  /// Label zona waktu, mis. "WIB". Boleh kosong.
  final String zonaWaktu;

  final VoidCallback onTapSholat;
  final VoidCallback onTapLokasi;

  /// Pintasan utama di bagian bawah kartu.
  final List<AksiCepatBeranda> aksi;

  /// Widget pintasan kustom. Kalau diisi, ini yang dipakai menggantikan
  /// [aksi] — misalnya grid akses cepat Beranda.
  final Widget? aksiWidget;

  @override
  State<RingkasanSholatCard> createState() => _RingkasanSholatCardState();
}

class _RingkasanSholatCardState extends State<RingkasanSholatCard> {
  Timer? _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = widget.now ?? DateTime.now();
    // Saat [widget.now] dipakai untuk pratinjau/pengujian, waktu dibuat
    // statis dan tidak perlu dihitung ulang setiap detik.
    if (widget.now == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _now = DateTime.now());
      });
    }
  }

  @override
  void didUpdateWidget(covariant RingkasanSholatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.now != widget.now) {
      _timer?.cancel();
      _timer = null;
      _now = widget.now ?? DateTime.now();
      if (widget.now == null) {
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted) return;
          setState(() => _now = DateTime.now());
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = AppColors.primary;
    final now = widget.now ?? _now;
    final berikutnya = hitungSholatBerikutnya(widget.times, now);

    final teks = strings(context);
    final namaSholat = berikutnya == null
        ? teks.shalatBerikutnya
        : (teks.isEn
            ? '${berikutnya.nama} prayer'
            : 'Sholat ${berikutnya.nama}');
    final catatanWaktu = widget.zonaWaktu.trim();

    return ModernCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _InfoRingkasan(
                  icon: Icons.access_time_rounded,
                  label: namaSholat,
                  onTap: widget.onTapSholat,
                  value: berikutnya == null
                      ? const _NilaiKosong()
                      : _MeterWaktuBerikutnya(
                          berikutnya: berikutnya,
                          zonaWaktu: catatanWaktu,
                        ),
                ),
              ),
              Container(
                width: 1,
                height: 38,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: scheme.outlineVariant.withValues(alpha: 0.55),
              ),
              Expanded(
                child: _InfoRingkasan(
                  icon: Icons.location_on_outlined,
                  label: strings(context).lokasiAnda,
                  value: Text(
                    widget.lokasi,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: scheme.onSurface,
                    ),
                  ),
                  onTap: widget.onTapLokasi,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.50),
          ),
          const SizedBox(height: 10),
          if (widget.aksiWidget != null)
            widget.aksiWidget!
          else
            Row(
              children: [
                for (final item in widget.aksi)
                  Expanded(
                    child: _AksiRingkasan(
                      item: item,
                      primary: primary,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Satu kolom informasi di bagian atas kartu: ikon, label kecil, dan nilai.
class _InfoRingkasan extends StatelessWidget {
  const _InfoRingkasan({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.09),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primary.withValues(alpha: 0.10),
                  ),
                ),
                child: Icon(icon, size: 18, color: primary),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: mutedTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 3),
                    DefaultTextStyle.merge(
                      style: TextStyle(color: scheme.onSurface),
                      child: value,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nilai sholat berikutnya: jam besar dan hitungan mundur di bawahnya.
class _MeterWaktuBerikutnya extends StatelessWidget {
  const _MeterWaktuBerikutnya({
    required this.berikutnya,
    required this.zonaWaktu,
  });

  final SholatBerikutnya berikutnya;
  final String zonaWaktu;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: berikutnya.jam,
                style: const TextStyle(
                  fontSize: 15.5,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if (zonaWaktu.isNotEmpty)
                TextSpan(
                  text: ' $zonaWaktu',
                  style: TextStyle(
                    fontSize: 9.5,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                    color: mutedTextColor(context),
                  ),
                ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          _formatSisa(berikutnya.sisa),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.1,
            fontWeight: FontWeight.w600,
            color: mutedTextColor(context),
          ),
        ),
      ],
    );
  }

  String _formatSisa(Duration sisa) {
    if (sisa.inSeconds <= 0) return 'waktunya tiba';

    final jam = sisa.inHours;
    final menit = sisa.inMinutes.remainder(60);
    final detik = sisa.inSeconds.remainder(60);

    if (jam > 0) {
      return '$jam jam ${menit.toString().padLeft(2, '0')} mnt lagi';
    }
    if (menit > 0) {
      return '$menit menit ${detik.toString().padLeft(2, '0')} dtk lagi';
    }
    return '$detik dtk lagi';
  }
}

/// Nilai pengganti saat jadwal sholat belum tersedia.
class _NilaiKosong extends StatelessWidget {
  const _NilaiKosong();

  @override
  Widget build(BuildContext context) {
    return Text(
      strings(context).aturJadwal,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 14,
        height: 1.1,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    );
  }
}

/// Satu pintasan di baris bawah kartu.
class _AksiRingkasan extends StatelessWidget {
  const _AksiRingkasan({
    required this.item,
    required this.primary,
  });

  final AksiCepatBeranda item;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.13),
                    ),
                  ),
                  child: Icon(item.icon, size: 20, color: primary),
                ),
                const SizedBox(height: 5),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
