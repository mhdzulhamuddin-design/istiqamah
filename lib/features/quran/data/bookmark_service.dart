import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';

import '../data/reading_local_datasource.dart';

/// Sumber tunggal untuk bookmark.
///
/// Sebelumnya setiap halaman yang butuh bookmark membaca SharedPreferences
/// sendiri dengan format "surahId:ayat". Akibatnya format itu jadi tersalin
/// di beberapa file dan bisa berbeda satu sama lain. Semua pembacaan dan
/// penulisan sekarang lewat kelas ini.
class BookmarkService {
  BookmarkService([ReadingLocalDatasource? datasource])
      : _sumber = datasource ?? ReadingLocalDatasource.instance;

  final ReadingLocalDatasource _sumber;

  /// Instensi tunggal, sama polanya dengan [prayerProvider] dan
  /// [murottalPlayer] yang sudah dipakai di aplikasi ini.
  static final BookmarkService instance = BookmarkService();

  bool _sudahMigrasi = false;

  ///Memastikan bookmark lama sudah pindah ke database.
  ///
  /// Aman dipanggil berkali-kali: pemindahan hanya benar-benar berjalan
  /// sekali, selebihnya dilewati.
  Future<HasilMigrasiBookmark> pastikanSudahMigrasi() async {
    if (_sudahMigrasi) {
      return const HasilMigrasiBookmark(
        sudahDijalankan: false,
        jumlahDitemukan: 0,
        jumlahBerhasil: 0,
        jumlahDitolak: 0,
      );
    }
    final hasil = await _sumber.migrasiBookmarkLama();
    _sudahMigrasi = true;
    if (hasil.sudahDijalankan && hasil.jumlahDitemukan > 0) {
      debugPrint(
        'BookmarkService: ${hasil.jumlahBerhasil} bookmark pindah ke database'
        '${hasil.adaYangDitolak ? ', ${hasil.jumlahDitolak} ditolak' : ''}.',
      );
    }
    return hasil;
  }

  /// Kunci dalam bentuk lama "surahId:ayat".
  ///
  /// Dipakai untuk tampilan yang memang butuh string, misalnya daftar
  /// bookmark yang dikelompokkan. Sumbernya sudah dari database.
  static String kunci(int surahId, int verseNumber) => '$surahId:$verseNumber';

  /// Pecah kunci "surahId:ayat". Null kalau formatnya salah.
  static ({int surahId, int verseNumber})? urai(String kunci) {
    final bagian = kunci.split(':');
    if (bagian.length != 2) return null;
    final surah = int.tryParse(bagian[0]);
    final ayat = int.tryParse(bagian[1]);
    if (surah == null || ayat == null) return null;
    return (surahId: surah, verseNumber: ayat);
  }

  /// Semua kunci bookmark, dari yang terbaru.
  Future<Set<String>> semuaKunci() async {
    await pastikanSudahMigrasi();
    final baris = await _sumber.getAllBookmarks();
    return baris.map((b) => kunci(b.surahId, b.verseNumber)).toSet();
  }

  /// Apakah ayat tertentu ditandai.
  Future<bool> ditandai(int surahId, int verseNumber) async {
    await pastikanSudahMigrasi();
    return await _sumber.getBookmark(surahId, verseNumber) != null;
  }

  /// Tandai atau lepaskan tanda ayat.
  ///
  /// Mengembalikan true kalau ayat menjadi ditandai, false kalau jadi
  /// dilepas. Nilai ini dipakai untuk menentukan ikon mana yang tampil,
  /// jadi harus sesuai dengan keadaan akhir di database.
  Future<bool> toggle(int surahId, int verseNumber) async {
    await pastikanSudahMigrasi();
    final ada = await _sumber.getBookmark(surahId, verseNumber);
    if (ada != null) {
      await _sumber.removeBookmark(
        surahId: surahId,
        verseNumber: verseNumber,
      );
      return false;
    }
    await _sumber.addBookmark(surahId: surahId, verseNumber: verseNumber);
    return true;
  }

  Future<void> tambah(int surahId, int verseNumber) async {
    await pastikanSudahMigrasi();
    await _sumber.addBookmark(surahId: surahId, verseNumber: verseNumber);
  }

  Future<void> hapus(int surahId, int verseNumber) async {
    await pastikanSudahMigrasi();
    await _sumber.removeBookmark(surahId: surahId, verseNumber: verseNumber);
  }

  Future<int> jumlah() async {
    await pastikanSudahMigrasi();
    return _sumber.countBookmarks();
  }

  /// Ganti seluruh daftar dari daftar kunci "surahId:ayat".
  ///
  /// Dipakai pemulihan dari backup. Kunci yang formatnya salah dihitung dan
  /// dilog, lalu ditolak, supaya tidak satu baris pun gagal diam-diam.
  Future<int> gantiSemuaDariKunci(Iterable<String> kunciList) async {
    await pastikanSudahMigrasi();
    final baru = <BookmarkTableCompanion>[];
    var ditolak = 0;
    final now = DateTime.now();
    for (final k in kunciList) {
      final hasil = urai(k);
      if (hasil == null || hasil.surahId < 1 || hasil.verseNumber < 1) {
        ditolak++;
        continue;
      }
      baru.add(
        BookmarkTableCompanion(
          surahId: Value(hasil.surahId),
          verseNumber: Value(hasil.verseNumber),
          createdAt: Value(now),
        ),
      );
    }
    await _sumber.replaceAllBookmarks(baru);
    if (ditolak > 0) {
      debugPrint(
          'BookmarkService: $ditolak kunci bookmark ditolak saat impor.');
    }
    return baru.length;
  }

  /// Data sumber untuk proses backup.
  ReadingLocalDatasource get datasource => _sumber;
}
