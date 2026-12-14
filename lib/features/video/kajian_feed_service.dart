import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'video_kajian_section.dart';

/// Layanan untuk mengambil ceramah terbaru langsung dari kanal YouTube.
///
/// YouTube menyediakan RSS publik per kanal tanpa API key:
/// `https://www.youtube.com/feeds/videos.xml?channel_id=...`
/// RSS ini memuat 15 video terakhir, jadi begitu ustad mengunggah video baru,
/// video itu otomatis muncul di aplikasi pada pembaruan berikutnya.
class KajianFeedService {
  KajianFeedService._();

  static final KajianFeedService instance = KajianFeedService._();

  /// Kunci penyimpanan sengaja publik supaya pratinjau bisa mengisinya
  /// dengan data contoh tanpa memanggil jaringan.
  static const String kunciCache = 'kajian_feed_terbaru';
  static const String kunciWaktu = 'kajian_feed_terbaru_waktu';

  /// Seberapa lama hasil RSS dianggap masih segar.
  static const Duration masaSegar = Duration(minutes: 30);

  /// Kanal yang dipantau. ID diambil dari halaman kanal resmi masing-masing.
  static const Map<String, String> kanal = {
    'Ustadz Abdul Somad Official': 'UClvc6c04-xEYKFFyeP3yjKA',
    'Hanan Attaki': 'UCIm0qD-5Yk38NM6KuQvfjfQ',
    'Khalid Basalamah Official': 'UCJHC3VbFsp7kJ2NxPGltwiw',
    'Yufid.TV': 'UCX-4mrOc5r691SzDhHtkOgw',
  };

  /// Kategori aplikasi yang dipakai untuk setiap kanal, supaya video hasil
  /// RSS tetap bisa disaring lewat filter yang sudah ada.
  static const Map<String, String> kategoriKanal = {
    'Ustadz Abdul Somad Official': 'UAS',
    'Hanan Attaki': 'Hanan Attaki',
    'Khalid Basalamah Official': 'Khalid Basalamah',
    'Yufid.TV': 'Tafsir',
  };

  final http.Client _client = http.Client();

  /// Ambil video terbaru. Memakai cache bila masih segar, kecuali [paksa].
  /// Kegagalan jaringan tidak pernah melempar: hasil lama tetap dipakai.
  Future<List<KajianVideo>> muat({bool paksa = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final tersimpan = _dariJson(prefs.getString(kunciCache));
    final waktu = prefs.getInt(kunciWaktu);
    final masihSegar = waktu != null &&
        DateTime.now().millisecondsSinceEpoch - waktu <
            masaSegar.inMilliseconds;

    if (!paksa && masihSegar && tersimpan.isNotEmpty) {
      KajianVideoSource.terbaru.value = tersimpan;
      return tersimpan;
    }

    final hasilPerKanal = await Future.wait(
      kanal.entries.map(
        (e) => _muatKanal(e.value, e.key, kategoriKanal[e.key] ?? 'Lainnya'),
      ),
    );

    final semua = hasilPerKanal.expand((items) => items).toList();
    if (semua.isEmpty) {
      KajianVideoSource.terbaru.value = tersimpan;
      return tersimpan;
    }

    semua.sort(
      (a, b) => (b.published?.millisecondsSinceEpoch ?? 0).compareTo(
        a.published?.millisecondsSinceEpoch ?? 0,
      ),
    );

    // Satu video bisa muncul di lebih dari satu kanal (repost). Simpan yang
    // pertama saja — urutan sudah dari yang terbaru.
    final unik = <String, KajianVideo>{};
    for (final video in semua) {
      unik.putIfAbsent(video.id, () => video);
    }
    final terpilih = unik.values.take(30).toList();

    await prefs.setString(
      kunciCache,
      jsonEncode(terpilih.map(_keJson).toList()),
    );
    await prefs.setInt(
      kunciWaktu,
      DateTime.now().millisecondsSinceEpoch,
    );
    KajianVideoSource.terbaru.value = terpilih;
    return terpilih;
  }

  Future<List<KajianVideo>> _muatKanal(
    String channelId,
    String namaKanal,
    String kategori,
  ) async {
    final url = Uri.https('www.youtube.com', '/feeds/videos.xml', {
      'channel_id': channelId,
    });
    try {
      final respon =
          await _client.get(url).timeout(const Duration(seconds: 10));
      if (respon.statusCode != 200) return const [];
      return parseRss(respon.body, namaKanal, kategori);
    } catch (e) {
      debugPrint('KajianFeedService: gagal memuat $namaKanal - $e');
      return const [];
    }
  }

  /// Uraikan RSS YouTube menjadi daftar [KajianVideo]. Dipisah supaya bisa
  /// diuji tanpa jaringan.
  static List<KajianVideo> parseRss(
    String isi,
    String namaKanal,
    String kategori,
  ) {
    final hasil = <KajianVideo>[];
    for (final match
        in RegExp(r'<entry>(.*?)</entry>', dotAll: true).allMatches(isi)) {
      final blok = match.group(1) ?? '';
      final id = _ambil(blok, 'yt:videoId');
      final judul = _dekode(_ambil(blok, 'title'));
      final tayang = DateTime.tryParse(_ambil(blok, 'published'));
      if (id.isEmpty || judul.isEmpty) continue;
      hasil.add(
        KajianVideo(
          id: id,
          title: judul,
          channel: namaKanal,
          category: kategori,
          published: tayang,
        ),
      );
    }
    return hasil;
  }

  static String _ambil(String blok, String tag) {
    final match = RegExp('<$tag>(.*?)</$tag>', dotAll: true).firstMatch(blok);
    return match?.group(1)?.trim() ?? '';
  }

  static String _dekode(String teks) => teks
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'");

  static Map<String, dynamic> _keJson(KajianVideo video) => {
        'id': video.id,
        'title': video.title,
        'channel': video.channel,
        'category': video.category,
        'published': video.published?.millisecondsSinceEpoch,
      };

  static List<KajianVideo> _dariJson(String? teks) {
    if (teks == null || teks.isEmpty) return const [];
    try {
      final decoded = jsonDecode(teks) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(
            (item) => KajianVideo(
              id: item['id'] as String,
              title: item['title'] as String,
              channel: item['channel'] as String,
              category: item['category'] as String,
              published: item['published'] == null
                  ? null
                  : DateTime.fromMillisecondsSinceEpoch(
                      item['published'] as int,
                    ),
            ),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
