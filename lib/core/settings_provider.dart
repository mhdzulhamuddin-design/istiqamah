import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider {
  static final SettingsProvider _instance = SettingsProvider._internal();
  factory SettingsProvider() => _instance;
  SettingsProvider._internal();

  // Font settings
  //
  // Rentang Arab jauh lebih lebar dari terjemahan: teks Arab butuh ukuran
  // besar agar harakat & tanda baca masih terbaca, sementara terjemahan
  // sudah nyaman di ukuran kecil.
  static const double arabicFontMin = 14;
  static const double arabicFontMax = 48;
  static const double arabicFontDefault = 24;
  static const double translationFontMin = 10;
  static const double translationFontMax = 28;
  static const double translationFontDefault = 16;

  /// Satu langkah tombol +/- (juga dipakai untuk membulatkan nilai slider).
  static const double fontSizeStep = 1;

  /// Pembatas nilai agar slider & nilai tersimpan selalu berada di rentang
  /// yang valid, sekaligus membulatkan agar tampilan tidak pecahan.
  static double clampFontSize(
    double value, {
    required double min,
    required double max,
  }) =>
      value.isNaN ? min : value.clamp(min, max).roundToDouble();

  final ValueNotifier<double> arabicFontSize = ValueNotifier(arabicFontDefault);
  final ValueNotifier<double> translationFontSize =
      ValueNotifier(translationFontDefault);
  final ValueNotifier<String> arabicFontType = ValueNotifier('Uthmanic');
  final ValueNotifier<bool> showTranslation = ValueNotifier(true);
  final ValueNotifier<bool> showTransliteration = ValueNotifier(false);

  // Audio settings
  final ValueNotifier<String> selectedQari =
      ValueNotifier('Mishary Rashid Alafasy');
  final ValueNotifier<String> audioQuality = ValueNotifier('Standar');
  final ValueNotifier<bool> backgroundPlayer = ValueNotifier(false);

  // Target aktivitas harian (dashboard "Aktivitas Hari Ini")
  final ValueNotifier<int> activityQuranTarget = ValueNotifier(10);
  final ValueNotifier<int> activityDzikirTarget = ValueNotifier(100);
  final ValueNotifier<int> activityMurottalTarget = ValueNotifier(15);

  // Theme settings
  /// Tema gelap dipakai sebagai tampilan awal aplikasi.
  final ValueNotifier<bool> darkMode = ValueNotifier(true);
  final ValueNotifier<String> headerTheme = ValueNotifier('emerald');

  /// Bahasa antarmuka: 'id' atau 'en'.
  final ValueNotifier<String> bahasa = ValueNotifier('id');

  Locale get locale =>
      bahasa.value == 'en' ? const Locale('en') : const Locale('id');

  static const Map<String, Map<String, Object>> headerThemes = {
    'emerald': {
      'name': 'Hijau Emerald',
      'primary': Color(0xFF176B5B),
      'dark': Color(0xFF0E4B40),
    },
    'teal': {
      'name': 'Toska',
      'primary': Color(0xFF0D7377),
      'dark': Color(0xFF095457),
    },
    'blue': {
      'name': 'Biru',
      'primary': Color(0xFF1565C0),
      'dark': Color(0xFF0D47A1),
    },
    'purple': {
      'name': 'Ungu',
      'primary': Color(0xFF6A1B9A),
      'dark': Color(0xFF4A148C),
    },
    'maroon': {
      'name': 'Marun',
      'primary': Color(0xFF8E1E1E),
      'dark': Color(0xFF5A1111),
    },
    'slate': {
      'name': 'Abu Gelap',
      'primary': Color(0xFF455A64),
      'dark': Color(0xFF263238),
    },
    // Tema puasa. Warnanya diambil dari langit sebelum fajar, karena waktu
    // imsak justru bagiancco yang paling terasa dari puasa, dan palet itu
    // belum dipakai tema lain di atas: ungu di sini lebih ke biru, dan
    // marun di sana sudah memakai merah.
    'imsak': {
      'name': 'Senja (Imsak)',
      'primary': Color(0xFF3C4A82),
      'dark': Color(0xFF232C56),
    },
  };

  Color get headerPrimary =>
      headerThemes[headerTheme.value]?['primary'] as Color? ??
      const Color(0xFF176B5B);

  Color get headerDark =>
      headerThemes[headerTheme.value]?['dark'] as Color? ??
      const Color(0xFF0E4B40);
  String get headerThemeName =>
      headerThemes[headerTheme.value]?['name'] as String? ?? 'Hijau Emerald';

  /// Gradien utama yang dipakai header/kartu, selalu mengikuti tema terpilih.
  LinearGradient get headerGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [headerPrimary, headerDark],
      );

  /// Gradien diagonal untuk kartu aksen (slider, tombol besar, dll).
  LinearGradient get accentGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [headerPrimary, headerDark],
      );

  // --- Penyimpanan tertunda -------------------------------------------------
  //
  // Slider ukuran font firing-nya sangat cepat (puluhan kali/detik). Kalau
  // setiap tick langsung `await SharedPreferences...`, antrean I/O menumpuk
  // dan UI ikut tersendat. Jadi: notifier di-update sinkron (UI responsif),
  // sedangkan penulisan ke disk dijadwalkan ulang (debounce) dan baru
  // dieksekusi setelah pengguna berhenti menggeser.

  SharedPreferences? _prefs;
  final Map<String, Future<void> Function(SharedPreferences prefs)>
      _pendingWrites = {};
  final Map<String, Timer> _writeTimers = {};

  /// Jeda diam sebelum penulisan ke disk. Cukup untuk menggabungkan
  /// gestur slider yang beruntun, tanpa terasa lambat saat aplikasi ditutup.
  static const Duration writeDebounce = Duration(milliseconds: 400);

  Future<SharedPreferences> get _prefsAsync async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// Jadwalkan penulisan nilai (koalescing per kunci: satu timer per key).
  void _persist(
    String key,
    Future<void> Function(SharedPreferences prefs) write,
  ) {
    _pendingWrites[key] = write;
    _writeTimers[key]?.cancel();
    _writeTimers[key] = Timer(writeDebounce, flushPendingWrites);
  }

  /// Tulis seluruh perubahan tertunda sekarang juga. Dipanggil otomatis
  /// oleh debounce, dan juga saat aplikasiDijeda agar nilai tidak hilang.
  Future<void> flushPendingWrites() async {
    if (_pendingWrites.isEmpty) return;
    final writes = Map<String, Future<void> Function(SharedPreferences)>.from(
        _pendingWrites);
    _pendingWrites.clear();
    for (final timer in _writeTimers.values) {
      timer.cancel();
    }
    _writeTimers.clear();
    final prefs = await _prefsAsync;
    // Tunggu penulisan benar-benar selesai. Observer di main.dart memanggil
    // ini saat aplikasi dijeda/ditutup; tanpa await, Future setDouble bisa
    // terpotong dan pengaturan terakhir kembali ke nilai lama.
    await Future.wait(writes.values.map((write) => write(prefs)));
  }

  Future<void> loadAll() async {
    final prefs = await _prefsAsync;
    // Nilai lama di luar rentang baru ikut dijepit agar slider tidak error.
    arabicFontSize.value = clampFontSize(
      prefs.getDouble('arabic_font_size') ?? arabicFontDefault,
      min: arabicFontMin,
      max: arabicFontMax,
    );
    translationFontSize.value = clampFontSize(
      prefs.getDouble('translation_font_size') ?? translationFontDefault,
      min: translationFontMin,
      max: translationFontMax,
    );
    arabicFontType.value = prefs.getString('arabic_font_type') ?? 'Uthmanic';
    showTranslation.value = prefs.getBool('show_translation') ?? true;
    showTransliteration.value = prefs.getBool('show_transliteration') ?? false;
    selectedQari.value =
        prefs.getString('selected_qari') ?? 'Mishary Rashid Alafasy';
    audioQuality.value = prefs.getString('audio_quality') ?? 'Standar';
    backgroundPlayer.value = prefs.getBool('background_player') ?? false;
    // Setiap aplikasi dibuka selalu mulai dengan tema gelap.
    darkMode.value = true;
    // Pilihan bahasa sengaja disembunyikan dari Pengaturan, jadi aplikasi
    // selalu memakai Bahasa Indonesia meski ada nilai lama di penyimpanan.
    bahasa.value = 'id';
    activityQuranTarget.value = prefs.getInt('activity_quran_target') ?? 10;
    activityDzikirTarget.value = prefs.getInt('activity_dzikir_target') ?? 100;
    activityMurottalTarget.value =
        prefs.getInt('activity_murottal_target') ?? 15;
    final savedTheme = prefs.getString('header_theme') ?? 'emerald';
    headerTheme.value =
        headerThemes.containsKey(savedTheme) ? savedTheme : 'emerald';
  }

  /// Ubah ukuran font Arab. Efeknya instan (notifier berubah synchronously
  /// agar pratinjau & halaman baca langsung menyesuaikan), penulisan ke
  /// SharedPreferences dijadwalkan ulang dan berjalan di belakang layar.
  void setArabicFontSize(double value) {
    final size = clampFontSize(value, min: arabicFontMin, max: arabicFontMax);
    if (size == arabicFontSize.value) return;
    arabicFontSize.value = size;
    _persist('arabic_font_size', (prefs) async {
      await prefs.setDouble('arabic_font_size', size);
    });
  }

  /// Ubah ukuran font terjemahan (pola responsif sama seperti Arab).
  void setTranslationFontSize(double value) {
    final size =
        clampFontSize(value, min: translationFontMin, max: translationFontMax);
    if (size == translationFontSize.value) return;
    translationFontSize.value = size;
    _persist('translation_font_size', (prefs) async {
      await prefs.setDouble('translation_font_size', size);
    });
  }

  /// Naik/turunkan ukuran font Arab satu langkah (tombol −/+ di pengaturan).
  void stepArabicFontSize(double delta) =>
      setArabicFontSize(arabicFontSize.value + delta);

  /// Naik/turunkan ukuran font terjemahan satu langkah.
  void stepTranslationFontSize(double delta) =>
      setTranslationFontSize(translationFontSize.value + delta);

  /// Kembalikan kedua ukuran teks ke bawaan.
  Future<void> resetFontSizes() async {
    setArabicFontSize(arabicFontDefault);
    setTranslationFontSize(translationFontDefault);
    await flushPendingWrites();
  }

  /// Terapkan satu paket ukuran sekaligus (chip cepat di pengaturan).
  ///
  /// Skala dihitung dari ukuran default, bukan angka tetap, sehingga tetap
  /// valid walau nilai default berubah di kemudian hari.
  void applyFontScale(double scale) {
    setArabicFontSize(arabicFontDefault * scale);
    setTranslationFontSize(translationFontDefault * scale);
  }

  Future<void> setArabicFontType(String value) async {
    arabicFontType.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('arabic_font_type', value);
  }

  Future<void> setShowTranslation(bool value) async {
    showTranslation.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_translation', value);
  }

  Future<void> setShowTransliteration(bool value) async {
    showTransliteration.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('show_transliteration', value);
  }

  Future<void> setSelectedQari(String value) async {
    selectedQari.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_qari', value);
  }

  Future<void> setAudioQuality(String value) async {
    audioQuality.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('audio_quality', value);
  }

  Future<void> setBackgroundPlayer(bool value) async {
    backgroundPlayer.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('background_player', value);
  }

  Future<void> setDarkMode(bool value) async {
    darkMode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  Future<void> setHeaderTheme(String value) async {
    if (!headerThemes.containsKey(value)) return;
    headerTheme.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('header_theme', value);
  }

  /// Ganti bahasa antarmuka. Perubahan notifier langsung memicu rebuild
  /// [MaterialApp] melalui `IstiqamahApp`.
  Future<void> setBahasa(String value) async {
    if (value != 'id' && value != 'en') return;
    bahasa.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bahasa_ui', value);
  }

  Future<void> setActivityQuranTarget(int value) async {
    if (value < 1) return;
    activityQuranTarget.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('activity_quran_target', value);
  }

  Future<void> setActivityDzikirTarget(int value) async {
    if (value < 1) return;
    activityDzikirTarget.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('activity_dzikir_target', value);
  }

  Future<void> setActivityMurottalTarget(int value) async {
    if (value < 1) return;
    activityMurottalTarget.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('activity_murottal_target', value);
  }
}
