import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Satu ringkasan aktivitas ibadah pada satu tanggal.
class DailyActivity {
  const DailyActivity({
    required this.date,
    required this.quranAyat,
    required this.dzikir,
    required this.murottalSeconds,
  });

  /// Tanggal `yyyy-MM-dd`.
  final String date;

  /// Ayat Al-Qur'an yang dibaca/didengar hari ini.
  final int quranAyat;

  /// Jumlah ketukan dzikir (tasbih) hari ini.
  final int dzikir;

  /// Durasi murottal didengarkan hari ini (detik).
  final int murottalSeconds;

  int get murottalMinutes => murottalSeconds ~/ 60;
}

/// Pencatat aktivitas ibadah harian (Quran, Dzikir, Murottal).
///
/// Sholat diambil langsung dari [prayerProvider] (sumber kebenaran tunggal),
/// sedangkan tiga lainnya dicatat di sini per tanggal perangkat sehingga
/// otomatis berganti hari tanpa menghapus riwayat sholat.
class ActivityService {
  ActivityService._();

  /// Naik setiap ada pencatatan; UI mendengarkan ini agar selalu segar.
  static final ValueNotifier<int> version = ValueNotifier(0);

  static final Map<String, int> _cache = {};
  static String _loadedDate = '';

  static String _todayKey() {
    final now = DateTime.now();
    return _dateKey(now);
  }

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String _key(String date, String field) => 'activity_${date}_$field';

  /// Muat angka hari ini ke memori (panggil sekali saat aplikasi dibuka).
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final date = _todayKey();
    _loadedDate = date;
    _cache[_key(date, 'quran')] = prefs.getInt(_key(date, 'quran')) ?? 0;
    _cache[_key(date, 'dzikir')] = prefs.getInt(_key(date, 'dzikir')) ?? 0;
    _cache[_key(date, 'murottal')] = prefs.getInt(_key(date, 'murottal')) ?? 0;
  }

  /// Baca ringkasan hari ini secara sinkron (dari memori).
  static DailyActivity todaySync() {
    final date = _todayKey();
    if (date != _loadedDate) {
      // Berganti hari saat aplikasi terbuka: mulai dari nol lagi.
      _loadedDate = date;
      _cache[_key(date, 'quran')] = 0;
      _cache[_key(date, 'dzikir')] = 0;
      _cache[_key(date, 'murottal')] = 0;
      _persist(date);
    }
    return DailyActivity(
      date: date,
      quranAyat: _cache[_key(date, 'quran')] ?? 0,
      dzikir: _cache[_key(date, 'dzikir')] ?? 0,
      murottalSeconds: _cache[_key(date, 'murottal')] ?? 0,
    );
  }

  static Future<void> _persist(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(date, 'quran'), _cache[_key(date, 'quran')] ?? 0);
    await prefs.setInt(_key(date, 'dzikir'), _cache[_key(date, 'dzikir')] ?? 0);
    await prefs.setInt(
        _key(date, 'murottal'), _cache[_key(date, 'murottal')] ?? 0);
  }

  static Future<void> _add(String field, int n) async {
    final date = _todayKey();
    if (date != _loadedDate) {
      _loadedDate = date;
      _cache[_key(date, 'quran')] = 0;
      _cache[_key(date, 'dzikir')] = 0;
      _cache[_key(date, 'murottal')] = 0;
    }
    _cache[_key(date, field)] = (_cache[_key(date, field)] ?? 0) + n;
    version.value++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(date, field), _cache[_key(date, field)] ?? 0);
  }

  /// Catat [n] ayat dibaca/didengar.
  static Future<void> recordQuranAyat(int n) => _add('quran', n);

  /// Catat [n] ketukan dzikir.
  static Future<void> recordDzikir(int n) => _add('dzikir', n);

  /// Catat [n] detik murottal didengarkan.
  static Future<void> recordMurottalSeconds(int n) => _add('murottal', n);

  /// Semua tanggal `yyyy-MM-dd` yang memiliki aktivitas ibadah tercatat.
  ///
  /// Satu hari dianggap aktif kalau minimal satu ayat dibaca, satu dzikir
  /// dicatat, atau satu detik murottal didengar. Sholat sengaja tidak ikut:
  /// statusnya disimpan [prayerProvider]/database, bukan SharedPreferences ini.
  static Future<Set<String>> tanggalAktif() async {
    final prefs = await SharedPreferences.getInstance();
    final pola =
        RegExp(r'^activity_(\d{4}-\d{2}-\d{2})_(quran|dzikir|murottal)$');
    final hasil = <String>{};
    for (final kunci in prefs.getKeys()) {
      final cocok = pola.firstMatch(kunci);
      if (cocok != null && (prefs.getInt(kunci) ?? 0) > 0) {
        hasil.add(cocok.group(1)!);
      }
    }
    return hasil;
  }

  /// Streak hari aktif sampai hari ini (atau sampai kemarin bila hari ini
  /// belum ada aktivitas).
  static Future<int> streakDays() async {
    final aktif = await tanggalAktif();
    var hari = DateTime.now();
    hari = DateTime(hari.year, hari.month, hari.day);
    if (!aktif.contains(_dateKey(hari))) {
      hari = hari.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (aktif.contains(_dateKey(hari))) {
      streak++;
      hari = hari.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Rentang aktif terpanjang yang pernah tercatat.
  static Future<int> bestStreak() async {
    final aktif = await tanggalAktif();
    if (aktif.isEmpty) return 0;
    final tanggal = aktif.map(DateTime.parse).toList()..sort();
    var terbaik = 0;
    var berjalan = 0;
    DateTime? sebelumnya;
    for (final hari in tanggal) {
      berjalan = (sebelumnya != null && hari.difference(sebelumnya).inDays == 1)
          ? berjalan + 1
          : 1;
      if (berjalan > terbaik) terbaik = berjalan;
      sebelumnya = hari;
    }
    return terbaik;
  }
}
