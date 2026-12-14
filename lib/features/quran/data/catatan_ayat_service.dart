import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Catatan pribadi pengguna pada satu ayat.
class CatatanAyat {
  const CatatanAyat({
    required this.surah,
    required this.ayah,
    required this.teks,
    required this.diperbarui,
  });

  final int surah;
  final int ayah;
  final String teks;
  final DateTime diperbarui;

  String get kunci => '$surah:$ayah';

  Map<String, dynamic> toJson() => {
        'surah': surah,
        'ayah': ayah,
        'teks': teks,
        'diperbarui': diperbarui.toIso8601String(),
      };

  factory CatatanAyat.fromJson(Map<String, dynamic> json) => CatatanAyat(
        surah: json['surah'] as int,
        ayah: json['ayah'] as int,
        teks: json['teks'] as String,
        diperbarui: DateTime.tryParse(json['diperbarui'] as String? ?? '') ??
            DateTime.now(),
      );
}

/// Penyimpanan catatan ayat berbasis SharedPreferences.
///
/// Sengaja lokal dulu: tidak ada skema Drift baru yang perlu migrasi, dan
/// catatan tetap bisa dipakai offline. Sinkronisasi bisa ditambahkan lalu
/// dengan membaca [semua()] dan menuliskan lewat [simpan()].
class CatatanAyatService {
  CatatanAyatService._();

  static const String _kunci = 'catatan_ayat_v1';

  /// Berubah setiap kali catatan ditambah/diubah/dihapus.
  static final ValueNotifier<int> versi = ValueNotifier<int>(0);

  static Map<String, CatatanAyat>? _cache;

  static Future<void> muat() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mentah = prefs.getString(_kunci);
      final daftar = <String, CatatanAyat>{};
      if (mentah != null && mentah.isNotEmpty) {
        final decoded = jsonDecode(mentah) as List<dynamic>;
        for (final item in decoded) {
          final catatan = CatatanAyat.fromJson(item as Map<String, dynamic>);
          daftar[catatan.kunci] = catatan;
        }
      }
      _cache = daftar;
      versi.value++;
    } catch (e) {
      debugPrint('CatatanAyat gagal dimuat: $e');
      _cache = <String, CatatanAyat>{};
    }
  }

  static Future<void> _pastikan() async {
    if (_cache != null) return;
    await muat();
  }

  static CatatanAyat? untuk(int surah, int ayah) {
    if (_cache == null) return null;
    return _cache!['$surah:$ayah'];
  }

  static List<CatatanAyat> semua() {
    if (_cache == null) return const [];
    final daftar = _cache!.values.toList()
      ..sort((a, b) => b.diperbarui.compareTo(a.diperbarui));
    return daftar;
  }

  static Future<void> simpan(int surah, int ayah, String teks) async {
    await _pastikan();
    final bersih = teks.trim();
    final cache = _cache!;
    if (bersih.isEmpty) {
      cache.remove('$surah:$ayah');
    } else {
      cache['$surah:$ayah'] = CatatanAyat(
        surah: surah,
        ayah: ayah,
        teks: bersih,
        diperbarui: DateTime.now(),
      );
    }
    await _tulis(cache);
  }

  static Future<void> hapus(int surah, int ayah) async {
    await _pastikan();
    final cache = _cache!..remove('$surah:$ayah');
    await _tulis(cache);
  }

  static Future<void> _tulis(Map<String, CatatanAyat> cache) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kunci,
        jsonEncode(cache.values.map((c) => c.toJson()).toList()),
      );
      versi.value++;
    } catch (e) {
      debugPrint('CatatanAyat gagal disimpan: $e');
    }
  }
}
