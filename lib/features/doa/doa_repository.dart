import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Satu doa dari API online (MyQuran v2).
class OnlineDoa {
  const OnlineDoa({
    required this.id,
    required this.judul,
    required this.arab,
    required this.ayat,
    required this.latin,
    required this.artinya,
    required this.source,
  });

  final int id;
  final String judul;

  /// Teks Arab doa.
  final String arab;

  /// Ayat terkait (bisa kosong).
  final String ayat;

  /// Latin/transliterasi (bisa kosong).
  final String latin;

  /// Terjemahan bahasa Indonesia.
  final String artinya;

  /// Sumber mentah API: quran, hadits, harian, ibadah, haji, pilihan, lainnya.
  final String source;

  /// Label sumber dalam bahasa Indonesia.
  String get sourceLabel => switch (source) {
        'quran' => 'Al-Qur\u2019an',
        'hadits' => 'Hadits',
        'harian' => 'Doa Harian',
        'ibadah' => 'Ibadah',
        'haji' => 'Haji',
        'pilihan' => 'Pilihan',
        _ => 'Lainnya',
      };

  factory OnlineDoa.fromJson(Map<String, dynamic> json, int fallbackId) =>
      OnlineDoa(
        id: int.tryParse('${json['id']}') ?? fallbackId,
        judul: '${json['judul'] ?? ''}',
        arab: '${json['doa'] ?? ''}',
        ayat: '${json['ayat'] ?? ''}',
        latin: '${json['latin'] ?? ''}',
        artinya: '${json['artinya'] ?? ''}',
        source: '${json['source'] ?? 'lainnya'}',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'doa': arab,
        'ayat': ayat,
        'latin': latin,
        'artinya': artinya,
        'source': source,
      };
}

/// Ambil daftar doa dari internet (https://api.myquran.com) dengan cache
/// offline agar tetap bisa dibuka tanpa koneksi.
class DoaRepository {
  static const _listUrl = 'https://api.myquran.com/v2/doa/semua';
  static const _cacheKey = 'doa_online_cache';

  /// Daftar sumber yang tersedia di API (urutan untuk chip filter).
  static const sources = [
    'quran',
    'hadits',
    'harian',
    'ibadah',
    'haji',
    'pilihan',
    'lainnya',
  ];

  /// Unduh daftar doa terbaru; simpan ke cache bila berhasil.
  static Future<List<OnlineDoa>> fetchOnlineDoas() async {
    final response = await http
        .get(Uri.parse(_listUrl))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat doa (kode ${response.statusCode})');
    }
    final items = parseList(response.body);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, response.body);
    return items;
  }

  /// Muat daftar doa dari cache (dipakai saat offline).
  static Future<List<OnlineDoa>> loadCachedDoas() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return parseList(raw);
    } catch (_) {
      return []; // cache rusak - abaikan
    }
  }

  static List<OnlineDoa> parseList(String body) {
    final decoded = json.decode(body) as Map<String, dynamic>;
    final data = decoded['data'] as List<dynamic>;
    return [
      for (var i = 0; i < data.length; i++)
        OnlineDoa.fromJson(data[i] as Map<String, dynamic>, i + 1),
    ];
  }
}
