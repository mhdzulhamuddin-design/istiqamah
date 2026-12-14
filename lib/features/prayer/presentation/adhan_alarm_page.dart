import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/theme.dart';
import '../../../core/auth/fitur_terkunci.dart';
import '../services/adhan_player.dart';
import '../services/prayer_notification_service.dart';
import '../providers/prayer_provider.dart';

/// Halaman alarm adzan full-screen (popup + lockscreen companion).
///
/// Dibuka otomatis saat:
/// 1. Pengguna mengetuk notifikasi adzan, atau
/// 2. [AdhanScheduler] mendeteksi waktu shalat tiba saat aplikasi terbuka.
///
/// Memutar suara adzan via [AdhanPlayer], menampilkan nama shalat,
/// waktu, dan tombol aksi.
class AdhanAlarmPage extends ConsumerStatefulWidget {
  final String prayerName;
  final String locationName;

  const AdhanAlarmPage({
    super.key,
    required this.prayerName,
    this.locationName = '',
  });

  @override
  ConsumerState<AdhanAlarmPage> createState() => _AdhanAlarmPageState();
}

class _AdhanAlarmPageState extends ConsumerState<AdhanAlarmPage> {
  bool _playing = false;
  String? _error;
  double _volume = 1.0;

  @override
  void initState() {
    super.initState();
    _loadVolume();
    _play();
  }

  Future<void> _loadVolume() async {
    final v = await AdhanPlayer.instance.getAdzanVolume();
    if (mounted) setState(() => _volume = v);
  }

  /// Ubah volume adzan bertahap (±10%), langsung terdengar.
  Future<void> _changeVolume(double delta) async {
    final next = (_volume + delta).clamp(0.0, 1.0);
    setState(() => _volume = next);
    await AdhanPlayer.instance.setAdzanVolume(next);
  }

  Future<void> _play() async {
    setState(() {
      _playing = true;
      _error = null;
    });
    try {
      await AdhanPlayer.instance.playAdhan(widget.prayerName);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playing = false;
        _error = 'Gagal memutar suara adzan. Periksa volume perangkat.';
      });
    }
  }

  Future<void> _stopAndClose({bool markDone = false}) async {
    await AdhanPlayer.instance.stop();
    if (markDone) {
      // Menandai sholat ditahan sampai pengguna masuk. Menolak di sini, bukan
      // di provider, karena penolakan perlu menjelaskan diri lewat dialog.
      final jalan = await Writer(ref).jalankan(
        context,
        () => prayerProvider.markCompleted(widget.prayerName),
        fitur: 'riwayat-sholat',
      );
      if (!mounted || !jalan) {
        // Adzan sudah berhenti, jadi layar tetap harus ditutup. Menahan
        // gantung di sini akan membiarkan pengguna terjebak di layar adzan
        // yang sudah tidak berbunyi.
        if (context.canPop()) context.pop();
        return;
      }
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/prayer-times');
    }
  }

  @override
  void dispose() {
    AdhanPlayer.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primary.withValues(alpha: 0.75),
              const Color(0xFF0B3D36),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.alarm, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'WAKTU SHALAT TIBA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.mosque,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.prayerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                if (widget.locationName.isNotEmpty)
                  Text(
                    widget.locationName,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 15,
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Hayya alas-shalah, hayya alal-falah',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.amber, fontSize: 13),
                  ),
                ],
                const Spacer(),
                // Kontrol volume adzan: kecilkan / persen / besarkan
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _changeVolume(-0.1),
                        icon: const Icon(Icons.remove,
                            color: Colors.white, size: 22),
                        tooltip: 'Kecilkan suara adzan',
                      ),
                      SizedBox(
                        width: 52,
                        child: Text(
                          '${(_volume * 100).round()}%',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _changeVolume(0.1),
                        icon: const Icon(Icons.add,
                            color: Colors.white, size: 22),
                        tooltip: 'Besarkan suara adzan',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Kontrol putar / henti
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filled(
                      onPressed: _playing ? null : _play,
                      icon: const Icon(Icons.play_arrow, size: 30),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.all(14),
                      ),
                      tooltip: 'Putar ulang adzan',
                    ),
                    const SizedBox(width: 16),
                    IconButton.filled(
                      onPressed: () => AdhanPlayer.instance.stop().then(
                            (_) => mounted
                                ? setState(() => _playing = false)
                                : null,
                          ),
                      icon: const Icon(Icons.stop, size: 30),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                      ),
                      tooltip: 'Hentikan adzan',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _stopAndClose(markDone: true),
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Sudah Sholat'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final router = GoRouter.of(context);
                          final canPop = router.canPop();
                          await AdhanPlayer.instance.stop();
                          await PrayerNotificationService.snoozeAdhan(
                            widget.prayerName,
                            minutes: 5,
                          );
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Adzan ditunda 5 menit dari sekarang.'),
                            ),
                          );
                          if (canPop) {
                            router.pop();
                          } else {
                            router.go('/prayer-times');
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Tunda 5 Menit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextButton(
                        onPressed: () => _stopAndClose(),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Tutup'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Penjadwal adzan di dalam aplikasi (saat aplikasi terbuka).
///
/// Notifikasi sistem menangani kasus aplikasi tertutup/terkunci.
/// Scheduler ini menangani kasus aplikasi sedang dibuka: memutar adzan
/// via [AdhanPlayer] + membuka [AdhanAlarmPage] tepat saat waktu tiba.
class AdhanScheduler {
  AdhanScheduler._();
  static final AdhanScheduler _instance = AdhanScheduler._();
  static AdhanScheduler get instance => _instance;

  Timer? _timer;
  Map<String, String> _times = {};
  String _location = '';
  void Function(String prayerName)? onAdhan;
  final Set<String> _firedToday = {};
  String _firedDay = '';

  /// Mulai pengecekan tiap 20 detik dengan jadwal [times] (HH:mm).
  ///
  /// Zona lokasi WAJIB diterapkan lebih dulu. Jadwal Aladhan sudah dalam zona
  /// lokasi (bukan zona perangkat), jadi membandingkannya dengan
  /// `DateTime.now()` perangkat membuat adzan bergeser satu jam di WITA dan
  /// dua jam di WIT bagi pengguna yang bepergian atau memilih lokasi lain.
  Future<void> start(Map<String, String> times, {String location = ''}) async {
    await PrayerNotificationService.terapkanZonaWaktuLokasi();
    _times = Map.of(times);
    _location = location;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _check());
    // Cek langsung sekali saat mulai.
    _check();
  }

  /// Menit dalam hari dari teks jam API, mis. `"12:15 (WITA)"` -> 735.
  ///
  /// Aladhan kadang menambahkan sufiks zona di belakang jam. Sufiks itu bukan
  /// bagian dari angka dan harus dibuang sebelum dibandingkan.
  static int? menitDariWaktu(String raw) {
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
    if (m == null) return null;
    final jam = int.tryParse(m.group(1)!);
    final menit = int.tryParse(m.group(2)!);
    if (jam == null || menit == null || jam > 23 || menit > 59) return null;
    return jam * 60 + menit;
  }

  /// True kalau [now] berada pada jendela waktu shalat [time].
  ///
  /// Jendela kecil dipakai karena timer berjalan tiap 20 detik: saat HP
  /// tidur, tick berikutnya bisa telat beberapa puluh detik. Membandingkan
  /// HH:mm persis membuat adzan terlewat; memberi toleransi 2 menit tetap
  /// aman karena _firedToday memastikan satu shalat hanya berbunyi sekali.
  static bool waktuShalatTiba(
    DateTime now,
    String time, {
    int toleransiMenit = 2,
  }) {
    final target = menitDariWaktu(time);
    if (target == null) return false;
    final selisih = (now.hour * 60 + now.minute) - target;
    return selisih >= 0 && selisih <= toleransiMenit;
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _check() {
    if (_times.isEmpty || onAdhan == null) return;
    // Zona lokasi, bukan zona perangkat. `tz.local` sudah diset oleh `start()`.
    final now = tz.TZDateTime.now(tz.local);
    final dayKey = '${now.year}-${now.month}-${now.day}';
    if (dayKey != _firedDay) {
      _firedDay = dayKey;
      _firedToday.clear();
    }
    for (final entry in _times.entries) {
      if (!waktuShalatTiba(now, entry.value)) continue;
      final kunci = '${entry.key}_$dayKey';
      if (_firedToday.contains(kunci)) continue;
      _firedToday.add(kunci);
      debugPrint('AdhanScheduler: waktu ${entry.key} tiba pada ${now.hour}:'
          '${now.minute.toString().padLeft(2, '0')} ${tz.local.name}');
      onAdhan!(entry.key);
      break;
    }
  }

  String get location => _location;
}
