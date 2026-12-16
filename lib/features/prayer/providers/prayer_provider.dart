import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../activity/star_service.dart';
import '../data/prayer_repository.dart';
import '../models/prayer_log.dart';
import '../services/prayer_notification_service.dart';
import '../../notifications/pemberitahuan_service.dart';

/// State fitur tandai sholat, dapat didengarkan oleh banyak halaman.
class PrayerProvider extends ChangeNotifier {
  PrayerProvider({PrayerRepository? repository})
      : _repository = repository ?? PrayerRepository();

  final PrayerRepository _repository;

  PrayerRepository get repository => _repository;

  /// Waktu sholat hari ini (dari cache jadwal / API).
  Map<String, String> _times = {};

  /// Status 5 sholat hari ini.
  Map<String, PrayerLog> _today = {};

  bool _loading = false;
  String? _error;

  Map<String, String> get times => _times;
  Map<String, PrayerLog> get today => _today;
  bool get loading => _loading;
  String? get error => _error;

  int get completedToday =>
      _today.values.where((s) => s.status == PrayerStatus.completed).length;

  double get todayFraction => completedToday / PrayerNames.total;

  int get todayPercent => (todayFraction * 100).round();

  PrayerStatus statusOf(String prayerName) =>
      _today[prayerName]?.status ?? PrayerStatus.unmarked;

  /// Muat ulang status hari ini (offline).
  ///
  /// Pemberitahuan pertama ditunda agar tidak memanggil `notifyListeners()`
  /// di tengah proses build widget.
  Future<void> loadToday() async {
    _loading = true;
    _error = null;
    // Tunda notifikasi ke akhir frame berikutnya.
    Future<void>.delayed(Duration.zero, notifyListeners);
    try {
      // Muat status dan jadwal dulu. Antrean penandaan dari notifikasi
      // memakai keduanya untuk mengisi prayerTime; kalau diproses lebih dulu
      // saat cold start, _today/_times masih kosong dan jam shalat tertulis
      // sebagai string kosong di database.
      _today = await _repository.statusForDate(DateTime.now());
      // Jadwal diambil dari cache supaya beranda bisa langsung menampilkan
      // sholat berikutnya tanpa menunggu pengguna membuka halaman Jadwal.
      await loadTimesFromCache();

      // Tandai-yang diketuk dari notifikasi hanya disimpan di
      // SharedPreferences (callback notifikasi bisa jalan di background
      // isolate, sedangkan Drift hanya aman disentuh dari main isolate).
      // Di sinilah antrean itu dipindahkan ke database sungguhan.
      await PrayerNotificationService.drainPendingMarks(
        (name) => _repository.markCompleted(
          date: DateTime.now(),
          prayerName: name,
          prayerTime: _times[name] ?? _today[name]?.prayerTime ?? '',
        ),
      );
    } catch (e, st) {
      debugPrint('prayerProvider.loadToday gagal: $e\n$st');
      _error = 'Gagal memuat data sholat';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Simpan jadwal hari ini (dipanggil halaman jadwal shalat).
  void setTimes(Map<String, String> times) {
    _times = Map.of(times);
    notifyListeners();
    // Jadwal baru berarti pusat pemberitahuan perlu disegarkan. Dijalankan
    // tanpa ditunggu supaya UI jadwal tidak ikut menunggu penulisan disk.
    unawaited(PemberitahuanService.instance.sinkronkanJadwalSholat(_times));
  }

  /// Isi jadwal hari ini dari cache lokal, tanpa jaringan.
  ///
  /// Kenapa ini perlu ada: sebelumnya [times] hanya diisi oleh halaman Jadwal
  /// Sholat, jadi beranda yang menampilkan "sholat berikutnya" selalu kosong
  /// selama pengguna belum membuka halaman itu.App sudah menjadwalkan notifikasi
  /// dari cache yang sama, jadi datanya pasti ada di perangkat.
  ///
  /// Sengaja tidak memanggil jaringan: beranda harus tetap bisa menampilkan
  /// jadwal walau sedang offline. Halaman Jadwal Sholat tetap menjadi
  /// tempatpenyegaran dari server.
  ///
  /// Mengembalikan true kalau jadwal berhasil dimuat.
  Future<bool> loadTimesFromCache() async {
    if (_times.isNotEmpty) return true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('prayer_timings_cache');
      if (raw == null || raw.isEmpty) return false;

      final decoded = json.decode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      final blok = decoded['timings'];
      if (blok is! Map<String, dynamic>) return false;

      final times = PrayerRepository.extractTimes(blok);
      if (times.isEmpty) return false;

      _times = Map.of(times);
      notifyListeners();
      unawaited(PemberitahuanService.instance.sinkronkanJadwalSholat(_times));
      return true;
    } catch (e) {
      debugPrint('prayerProvider.loadTimesFromCache gagal: $e');
      return false;
    }
  }

  /// Tandai sudah sholat. Hanya dipanggil dari aksi pengguna.
  ///
  /// Setiap sholat yang selesai memberi 10 bintang, sama seperti check-in.
  Future<void> markCompleted(String prayerName) async {
    final sudahSelesai = statusOf(prayerName) == PrayerStatus.completed;
    final time = _times[prayerName] ?? _today[prayerName]?.prayerTime ?? '';
    final log = await _repository.markCompleted(
      date: DateTime.now(),
      prayerName: prayerName,
      prayerTime: time,
    );
    _today = {..._today, prayerName: log};
    if (!sudahSelesai) await StarService.instance.tambah();
    notifyListeners();
  }

  /// Batalkan tandaan. Bintang yang diberikan ikut dikurangi.
  Future<void> cancelMark(String prayerName) async {
    final sebelumSelesai = statusOf(prayerName) == PrayerStatus.completed;
    final time = _times[prayerName] ?? _today[prayerName]?.prayerTime ?? '';
    final log = await _repository.cancelMark(
      date: DateTime.now(),
      prayerName: prayerName,
      prayerTime: time,
    );
    _today = {..._today, prayerName: log};
    if (sebelumSelesai) await StarService.instance.kurangi();
    notifyListeners();
  }

  Future<DayProgress> progressFor(DateTime date) =>
      _repository.progressFor(date);

  Future<Map<String, Map<String, PrayerLog>>> history({
    required DateTime from,
    required DateTime to,
  }) =>
      _repository.history(from: from, to: to);

  Future<PrayerStatistics> statistics() => _repository.statistics();

  Future<List<DayProgress>> weeklyBars() => _repository.weeklyBars();
}

/// Instance global agar halaman mana pun bisa mendengarkan perubahan.
final prayerProvider = PrayerProvider();
