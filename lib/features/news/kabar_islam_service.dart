import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Satu berita Islam dari sumber yang dipakai aplikasi.
class BeritaIslam {
  const BeritaIslam({
    required this.title,
    required this.url,
    required this.source,
    required this.description,
    required this.category,
    this.publishedAt,
    this.imageUrl,
  });

  final String title;
  final String url;

  /// Nama media, ditulis pendek untuk ditampilkan di kartu.
  final String source;

  final String description;
  final String category;

  final DateTime? publishedAt;
  final String? imageUrl;

  factory BeritaIslam.fromJson(Map<String, dynamic> json) => BeritaIslam(
        title: json['title'] as String? ?? '',
        url: json['url'] as String? ?? '',
        source: json['source'] as String? ?? 'Republika',
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? 'Khazanah',
        publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? ''),
        imageUrl: json['imageUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'url': url,
        'source': source,
        'description': description,
        'category': category,
        'publishedAt': publishedAt?.toIso8601String(),
        'imageUrl': imageUrl,
      };
}

/// Hasil pemuatan dari jaringan atau cache.
class KabarIslamResult {
  const KabarIslamResult({
    required this.items,
    required this.fromCache,
    this.error,
  });

  final List<BeritaIslam> items;
  final bool fromCache;

  /// Keterangan singkat kalau pemuatan dari jaringan gagal.
  ///
  /// Nilainya sengaja kasar (mis. `HTTP 500`) dan tidak ditampilkan apa adanya
  /// ke pengguna; dipakai sebagai petunjuk untuk tombol "Coba lagi".
  final String? error;
}

/// Pembaca RSS Khazanah Republika.
///
/// Sengaja tidak bergantung pada paket XML eksternal: feed yang dipakai satu
/// dan sederhana, dan parser kecil ini sudah dites dengan sampel yang sama.
/// Cache disimpan di SharedPreferences supaya Beranda/halaman tetap bisa
/// menampilkan berita lama saat offline.
class KabarIslamService {
  const KabarIslamService();

  static const _rssUrl = 'https://www.republika.co.id/rss/khazanah';
  static const _cacheKey = 'berita_islam_cache_v1';
  static const _timeout = Duration(seconds: 15);

  Future<KabarIslamResult> load() async {
    try {
      final response = await http.get(
        Uri.parse(_rssUrl),
        headers: {
          'User-Agent':
              'Istiqamah/1.0 (+https://play.google.com/store/apps/details?id=app.istiqamah.app)',
          'Accept': 'application/rss+xml, application/xml, text/xml, */*',
        },
      ).timeout(_timeout);

      if (response.statusCode != 200) {
        return _fromCache(error: 'HTTP ${response.statusCode}');
      }

      final items = parseBerita(response.body);
      if (items.isEmpty) {
        return _fromCache(error: 'Feed kosong');
      }

      await saveCache(items);
      return KabarIslamResult(items: items, fromCache: false);
    } catch (e) {
      return _fromCache(error: 'Jaringan bermasalah');
    }
  }

  Future<KabarIslamResult> _fromCache({String? error}) async {
    final cached = await loadCache();
    return KabarIslamResult(
      items: cached,
      fromCache: true,
      error: cached.isEmpty ? error : null,
    );
  }

  static Future<List<BeritaIslam>> loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>) BeritaIslam.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> saveCache(List<BeritaIslam> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_cacheKey, encoded);
  }

  /// Mengubah XML RSS menjadi daftar berita.
  ///
  /// Sengaja hanya membaca `<item>` dan beberapa field penting; tag lain
  /// diabaikan supaya tidak rapuh kalau bagian feed berubah.
  static List<BeritaIslam> parseBerita(String xml) {
    final items = <BeritaIslam>[];
    final itemRegex = RegExp(r'<item>(.*?)</item>', dotAll: true);

    for (final match in itemRegex.allMatches(xml)) {
      final item = match.group(1);
      if (item == null || item.isEmpty) continue;

      final title = _teks(item, 'title');
      final url = _teks(item, 'link');
      if (title.isEmpty || url.isEmpty) continue;

      final description = _bersih(_teks(item, 'description'));
      final category = _bersih(_teks(item, 'category'));
      final pubDate = _teks(item, 'pubDate');
      final imageUrl = _mediaContent(item);

      items.add(
        BeritaIslam(
          title: _bersih(title),
          url: url,
          source: 'Republika',
          description: description,
          category: category.isEmpty ? 'Khazanah' : category,
          publishedAt: _parsePubDate(pubDate),
          imageUrl: imageUrl,
        ),
      );
    }

    return items;
  }

  static String? _mediaContent(String item) {
    final media = RegExp(
      r'<media:content[^\n]*?url="([^"]+)"',
      dotAll: true,
    ).firstMatch(item);
    if (media != null) return media.group(1)!;

    final enclosure = RegExp(
      r'<enclosure[^\n]*?url="([^"]+)"',
      dotAll: true,
    ).firstMatch(item);
    if (enclosure != null) return enclosure.group(1)!;

    return null;
  }

  static String _teks(String item, String tag) {
    final cdata = RegExp(
      '<$tag[^>]*><!\\[CDATA\\[(.*?)\\]\\]></$tag>',
      dotAll: true,
    ).firstMatch(item);
    if (cdata != null) return (cdata.group(1) ?? '').trim();

    final biasa = RegExp(
      '<$tag[^>]*>([\\s\\S]*?)</$tag>',
      dotAll: true,
    ).firstMatch(item);
    return (biasa?.group(1) ?? '').trim();
  }

  static String _bersih(String input) {
    var teks = input.trim();
    if (teks.startsWith('<![CDATA[') && teks.endsWith(']]>')) {
      teks = teks.substring(9, teks.length - 3);
    }
    teks = teks.replaceAll(RegExp(r'<[^>]+>'), ' ');
    teks = _unescape(teks);
    return teks.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _unescape(String teks) {
    var hasil = teks;
    const named = {
      '&lt;': '<',
      '&gt;': '>',
      '&amp;': '&',
      '&quot;': '"',
      '&apos;': "'",
      '&#39;': "'",
      '&#x27;': "'",
      '&nbsp;': ' ',
      '&hellip;': '…',
      '&#8230;': '…',
      '&#8217;': '’',
      '&#8216;': '‘',
      '&#8220;': '“',
      '&#8221;': '”',
      '&#8211;': '–',
      '&#8212;': '—',
    };
    named.forEach((from, to) => hasil = hasil.replaceAll(from, to));

    final numeric = RegExp(r'&#(x?[0-9A-Fa-f]+);');
    return hasil.replaceAllMapped(numeric, (m) {
      final kodeRaw = m.group(1)!;
      final kode = kodeRaw.startsWith('x') || kodeRaw.startsWith('X')
          ? int.tryParse(kodeRaw.substring(1), radix: 16)
          : int.tryParse(kodeRaw);
      return kode == null ? m.group(0)! : String.fromCharCode(kode);
    });
  }

  static DateTime? _parsePubDate(String value) {
    final bersih = value.trim();
    if (bersih.isEmpty) return null;

    final months = <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final match = RegExp(
      r'(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?',
    ).firstMatch(bersih);
    if (match == null) return DateTime.tryParse(bersih);

    final hari = int.tryParse(match.group(1)!);
    final bulan = months[match.group(2)!.toLowerCase()];
    final tahun = int.tryParse(match.group(3)!);
    final jam = int.tryParse(match.group(4)!);
    final menit = int.tryParse(match.group(5)!);
    final detik = int.tryParse(match.group(6) ?? '0');
    if (hari == null ||
        tahun == null ||
        jam == null ||
        menit == null ||
        detik == null ||
        bulan == null) {
      return null;
    }
    // Feed RSS dari pihak ketiga bisa memuat tanggal mustahil. Satu item
    // rusak tidak boleh menggagalkan seluruh daftar kabar.
    if (hari < 1 || hari > 31 || jam > 23 || menit > 59 || detik > 59) {
      return null;
    }

    return DateTime(tahun, bulan, hari, jam, menit, detik);
  }
}
