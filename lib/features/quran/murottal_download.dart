import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/qari_catalog.dart';
import '../../../core/quran_repository.dart';

/// Unduh audio murottal per surah agar bisa diputar offline.
///
/// Berkas disimpan di dokumen aplikasi:
/// `murottal/{qariId}/{bitrate}/{surahId}/{globalAyah}.mp3`
/// dan dicatat di SharedPreferences (`murottal_dl`) agar mudah didata.
class MurottalDownload {
  MurottalDownload._();

  static const _prefsKey = 'murottal_dl';
  static final Map<int, bool> _cancelFlags = {};

  static String fileName(int globalAyah) => '$globalAyah.mp3';

  /// Folder dokumen aplikasi, di-cache sekali.
  ///
  /// Sebelumnya setiap pemanggilan [localPath] memanggil
  /// `getApplicationDocumentsDirectory()` sendiri. Itu platform channel call
  /// (Dart ke native dan kembali), dan dipanggil sekali per ayat - untuk
  /// Al-Baqarah saja berarti 286 panggilan berurutan sebelum audio bisa mulai,
  /// sehingga tombol Putak terlihat macet. Lokasi ini tidak pernah berubah
  /// selama aplikasi hidup, jadi cukup satu kali.
  static Directory? _documentsDir;

  static Future<Directory> _documents() async =>
      _documentsDir ??= await getApplicationDocumentsDirectory();

  /// Path direktori murottal tanpa membuatnya (dipakai untuk mengecek isi).
  static Future<Directory?> _surahDirIfExists(
    int surahId,
    String qariId,
    int bitrate,
  ) async {
    final base = await _documents();
    final dir = Directory(
      p.join(base.path, 'murottal', qariId, '$bitrate', '$surahId'),
    );
    return await dir.exists() ? dir : null;
  }

  /// Satu kali listing nama berkas dalam folder murottah sebuah surah.
  ///
  /// Menggantikan pengecekan satu per satu, yang untuk surah panjang berarti
  /// ratusan operasi berkas.
  static Future<Set<String>> _downloadedFileNames(
    int surahId,
    String qariId,
    int bitrate,
  ) async {
    final dir = await _surahDirIfExists(surahId, qariId, bitrate);
    if (dir == null) return const <String>{};
    final names = <String>{};
    try {
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is File) names.add(p.basename(entity.path));
      }
    } on IOException {
      // Folder hilang atau tidak bisa dibaca: dianggap belum ada unduhan.
      return const <String>{};
    }
    return names;
  }

  static Future<Directory> _surahDir(
    int surahId,
    String qariId,
    int bitrate,
  ) async {
    final base = await _documents();
    final dir = Directory(
      p.join(base.path, 'murottal', qariId, '$bitrate', '$surahId'),
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static String audioUrl(String qariId, int bitrate, int globalAyah) {
    final qari = qariById(qariId);
    if (qari != null) return qari.everyAyahUrl(bitrate, globalAyah);
    // Qari yang tidak dikenal (mis. data unduhan lama): pakai pola URL apa
    // adanya supaya pemanggil tetap mendapat kesempatan memutarnya.
    return 'https://cdn.islamic.network/quran/audio/$bitrate/$qariId/$globalAyah.mp3';
  }

  /// Urutan bitrate yang dicoba.
  ///
  /// Tidak semua qari menyediakan semua kualitas di EveryAyah:
  /// Shuraim hanya 64, Abdul Basit 64/192, Alafasy & Maher 64/128.
  static const supportedBitrates = [192, 128, 64];
  static final Map<String, int> _probeCache = {};

  /// Hasil probe yang gagal, disimpan singkat supaya tidak diulang.
  ///
  /// Tanpa ini, setiap tap tombol Putar saat offline akan mencoba beberapa
  /// bitrate x beberapa detik sebelum akhirnya gagal.
  static final Map<String, DateTime> _probeFailureCache = {};
  static const Duration _probeFailureTtl = Duration(minutes: 10);
  static const Duration _probeTimeout = Duration(seconds: 5);

  /// Urutan bitrate: pilihan pengguna lebih dulu, lalu yang lain.
  static List<int> _bitrateCandidates(int preferred) {
    final list = <int>[preferred];
    for (final b in const [128, 64, 192]) {
      if (!list.contains(b)) list.add(b);
    }
    return list;
  }

  /// HEAD satu URL.
  ///
  /// Hasil `null` berarti jaringan tidak bisa dihubungi (bukan 403/404),
  /// sehingga pemanggil bisa berhenti mencoba bitrate lain dan langsung
  /// beralih ke CDN cadangan.
  static Future<bool?> _headOk(String url, {http.Client? client}) async {
    final ownClient = client == null;
    final c = client ?? http.Client();
    try {
      final res = await c.head(Uri.parse(url)).timeout(_probeTimeout);
      return res.statusCode == 200;
    } catch (e) {
      debugPrint('HEAD $url gagal: $e');
      return null;
    } finally {
      if (ownClient) c.close();
    }
  }

  /// Cari bitrate yang benar-benar tersedia untuk qari ini (HEAD ayat 1).
  /// Beberapa kombinasi qari x kualitas tidak ada di CDN (403).
  static Future<int> probeBitrate(String qariId, int preferred) async {
    final key = '$qariId:$preferred';
    final cached = _probeCache[key];
    if (cached != null) return cached;

    final failedAt = _probeFailureCache[key];
    if (failedAt != null) {
      if (DateTime.now().difference(failedAt) < _probeFailureTtl) {
        return preferred;
      }
      _probeFailureCache.remove(key);
    }

    final client = http.Client();
    try {
      for (final b in _bitrateCandidates(preferred)) {
        final ok = await _headOk(audioUrl(qariId, b, 1), client: client);
        if (ok == true) {
          _probeCache[key] = b;
          return b;
        }
        // Jaringan mati: mencoba bitrate lain hanya memperlambat kegagalan.
        if (ok == null) break;
      }
    } finally {
      client.close();
    }
    // Semua gagal. Dicatat supaya percobaan berikutnya tidak mengulang
    // penantian panjang yang sama; pemutar yang akan melapor ke pengguna.
    _probeFailureCache[key] = DateTime.now();
    return preferred;
  }

  static final Map<String, PlaybackAudio> _playbackCache = {};
  static final Map<String, DateTime> _playbackFailureCache = {};
  static const Duration _playbackFailureTtl = Duration(minutes: 2);

  /// Tentukan sumber yang benar-benar bisa diputar untuk [qari].
  ///
  /// Urutan percobaan: bitrate pilihan di CDN utama, bitrate lain yang
  /// tersedia, lalu CDN cadangan audio.qurancdn.com. Hasilnya di-cache agar
  /// tap berikutnya tidak perlu melakukan HEAD lagi.
  static Future<PlaybackAudio> resolvePlayback(
    QariInfo qari,
    int preferredBitrate,
  ) async {
    final key = '${qari.everyAyahId}:$preferredBitrate';
    final cached = _playbackCache[key];
    if (cached != null) return cached;

    final failedAt = _playbackFailureCache[key];
    if (failedAt != null &&
        DateTime.now().difference(failedAt) < _playbackFailureTtl) {
      return PlaybackAudio(qari: qari, bitrate: preferredBitrate);
    }
    _playbackFailureCache.remove(key);

    final client = http.Client();
    try {
      for (final bitrate in _bitrateCandidates(preferredBitrate)) {
        final ok = await _headOk(qari.everyAyahUrl(bitrate, 1), client: client);
        if (ok == true) {
          final result = PlaybackAudio(qari: qari, bitrate: bitrate);
          _playbackCache[key] = result;
          return result;
        }
        if (ok == null) break;
      }

      // CDN utama tidak bisa dipakai. Coba cadangan bila qari ini punya.
      if (qari.hasBackup) {
        final ok = await _headOk(qari.backupUrl(1, 1)!, client: client);
        if (ok == true) {
          final result = PlaybackAudio(
            qari: qari,
            bitrate: preferredBitrate,
            viaBackup: true,
          );
          _playbackCache[key] = result;
          return result;
        }
      }

      // Jangan kunci pengguna terlalu lama hanya karena sinyal sedang buruk.
      _playbackFailureCache[key] = DateTime.now();
      debugPrint(
        'resolvePlayback: tidak ada sumber yang merespons untuk '
        '${qari.everyAyahId} ($preferredBitrate kbps)',
      );
      return PlaybackAudio(qari: qari, bitrate: preferredBitrate);
    } finally {
      client.close();
    }
  }

  /// Varian terunduh lengkap untuk surah (`{qari, bitrate, count, at}`), atau
  /// null bila belum ada / tidak lengkap.
  ///
  /// Jumlah ayat dan nomor ayat global diambil dari data Al-Qur'an, bukan dari
  /// pemanggil. Sebelumnya parameter `verseCount` dan `globalStart` diisi
  /// dengan angka sembarang (9999 dan 0), sehingga pemeriksaan berkas gagal di
  /// ayat pertama dan halaman "Kelola Unduhan" selalu kosong.
  static Future<Map<String, dynamic>?> downloadedVariant(int surahId) async {
    final prefs = await SharedPreferences.getInstance();
    final map = _readMap(prefs);
    final entry = map['$surahId'];
    if (entry is! Map) return null;
    final qari = '${entry['qari']}';
    final bitrate = int.tryParse('${entry['bitrate']}') ?? 64;

    final verses = QuranRepository.verses(surahId);
    if (verses.isEmpty) return null;
    final count = int.tryParse('${entry['count']}') ?? 0;
    // Simpanannya harus cocok dengan jumlah ayat surah, kalau tidak berarti
    // unduhan sudah tidak sinkron dengan data.
    if (count != verses.length) return null;

    final globalStart = QuranRepository.getGlobalAyahNumber(surahId, 1);
    if (!await isDownloaded(surahId, qari, bitrate, count, globalStart)) {
      return null;
    }
    return {
      'qari': qari,
      'bitrate': bitrate,
      'count': count,
      'at': '${entry['at'] ?? ''}',
    };
  }

  /// Path berkas lokal bila sudah terunduh, null bila belum.
  static Future<String?> localPath(
    int surahId,
    String qariId,
    int bitrate,
    int globalAyah,
  ) async {
    final base = await _documents();
    final f = File(p.join(
      base.path,
      'murottal',
      qariId,
      '$bitrate',
      '$surahId',
      fileName(globalAyah),
    ));
    return await f.exists() ? f.path : null;
  }

  /// True bila seluruh ayat surah sudah terunduh untuk qari & kualitas ini.
  static Future<bool> isDownloaded(
    int surahId,
    String qariId,
    int bitrate,
    int verseCount,
    int globalStart,
  ) async {
    if (verseCount <= 0) return false;
    final names = await _downloadedFileNames(surahId, qariId, bitrate);
    if (names.length < verseCount) return false;
    for (var i = 0; i < verseCount; i++) {
      if (!names.contains(fileName(globalStart + i))) return false;
    }
    return true;
  }

  /// Unduh seluruh ayat surah. [onProgress] menerima 0.0..1.0.
  /// Lempar [CancelledDownload] bila dibatalkan via [cancel].
  static Future<void> downloadSurah({
    required int surahId,
    required String qariId,
    required int bitrate,
    required int verseCount,
    required int globalStart,
    void Function(double progress)? onProgress,
  }) async {
    _cancelFlags[surahId] = false;
    // Pastikan bitrate yang diunduh benar-benar tersedia di CDN.
    final effBitrate = await probeBitrate(qariId, bitrate);
    final dir = await _surahDir(surahId, qariId, effBitrate);
    final client = http.Client();
    try {
      for (var i = 0; i < verseCount; i++) {
        if (_cancelFlags[surahId] == true) {
          throw CancelledDownload();
        }
        final globalAyah = globalStart + i;
        final file = File(p.join(dir.path, fileName(globalAyah)));
        if (!await file.exists()) {
          final res = await client.get(
            Uri.parse(audioUrl(qariId, effBitrate, globalAyah)),
          );
          if (res.statusCode != 200) {
            throw Exception(
                'Gagal mengunduh ayat $globalAyah (${res.statusCode})');
          }
          await file.writeAsBytes(res.bodyBytes);
        }
        onProgress?.call((i + 1) / verseCount);
      }
      await _markDownloaded(surahId, qariId, effBitrate, verseCount);
    } finally {
      client.close();
      _cancelFlags.remove(surahId);
    }
  }

  /// Minta pembatalan unduhan surah yang sedang berjalan.
  static void cancel(int surahId) {
    _cancelFlags[surahId] = true;
  }

  static Future<void> _markDownloaded(
    int surahId,
    String qariId,
    int bitrate,
    int verseCount,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final map = _readMap(prefs);
    map['$surahId'] = {
      'qari': qariId,
      'bitrate': bitrate,
      'count': verseCount,
      'at': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_prefsKey, json.encode(map));
  }

  static Map<String, dynamic> _readMap(SharedPreferences prefs) {
    try {
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return {};
      return Map<String, dynamic>.from(json.decode(raw));
    } catch (_) {
      return {};
    }
  }

  /// Daftar ID surah yang pernah terunduh (semua varian qari).
  static Future<List<int>> downloadedSurahIds() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _readMap(prefs);
    final ids = <int>[];
    for (final k in map.keys) {
      final id = int.tryParse(k);
      if (id != null) ids.add(id);
    }
    ids.sort();
    return ids;
  }

  /// Hapus seluruh berkas unduhan satu surah (semua qari/kualitas).
  static Future<void> deleteSurah(int surahId) async {
    final base = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(base.path, 'murottal'));
    if (await root.exists()) {
      await for (final qari in root.list()) {
        if (qari is! Directory) continue;
        await for (final br in qari.list()) {
          if (br is! Directory) continue;
          final target = Directory(p.join(br.path, '$surahId'));
          if (await target.exists()) {
            await target.delete(recursive: true);
          }
        }
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final map = _readMap(prefs);
    map.remove('$surahId');
    await prefs.setString(_prefsKey, json.encode(map));
  }

  /// Hapus SEMUA unduhan murottal.
  static Future<void> deleteAll() async {
    final base = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(base.path, 'murottal'));
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  /// Total ukuran unduhan dalam byte.
  static Future<int> totalBytes() async {
    var total = 0;
    try {
      final base = await getApplicationDocumentsDirectory();
      final root = Directory(p.join(base.path, 'murottal'));
      if (!await root.exists()) return 0;
      await for (final e in root.list(recursive: true)) {
        if (e is File) total += await e.length();
      }
    } catch (e) {
      // Total ukuran unduhan ditampilkan di "Kelola Unduhan". Kalau gagal
      // dihitung, angka yang tampil terlihat benar padahal bukan.
      debugPrint('MurottalDownload GAGAL hitung total ukuran: $e');
    }
    return total;
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class CancelledDownload implements Exception {}

/// Sumber audio yang siap diputar: qari, bitrate, dan CDN mana yang dipakai.
class PlaybackAudio {
  const PlaybackAudio({
    required this.qari,
    required this.bitrate,
    this.viaBackup = false,
  });

  final QariInfo qari;
  final int bitrate;

  /// true bila berkas diambil dari audio.qurancdn.com, bukan EveryAyah.
  final bool viaBackup;

  /// URL satu ayat pada sumber ini.
  String url({
    required int surahId,
    required int ayahInSurah,
    required int globalAyah,
  }) {
    if (viaBackup) {
      final backup = qari.backupUrl(surahId, ayahInSurah);
      if (backup != null) return backup;
    }
    return qari.everyAyahUrl(bitrate, globalAyah);
  }
}
