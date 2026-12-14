import '../../../core/quran_data.dart';

/// Satu blok bacaan yang ditampilkan di halaman panduan sholat.
///
/// Dua sumber teks, dipisahkan dengan sengaja:
///
/// * Ayat Al-Qur'an diambil lewat [dariQuran], sehingga teks Arab,
///   terjemahan, dan transliterasinya datang dari asset yang sama dengan
///   halaman baca Al-Qur'an. Tidak ada salinan kedua yang bisa berbeda.
/// * Kalimat yang bukan ayat diambil dari [BacaanNonQuran].
class Bacaan {
  const Bacaan({
    required this.judul,
    this.arab = '',
    this.latin = '',
    this.arti = '',
    this.catatan,
    this.surah,
    this.ayat,
  });

  /// Nama bacaan, mis. "Niat Sholat Subuh" atau "Tasbih Ruku".
  final String judul;

  /// Teks Arab. Untuk ayat, biarkan kosong lalu isi lewat [dariQuran].
  final String arab;

  /// Ejaan latin untuk membantu yang belum fasih membaca huruf Arab.
  final String latin;

  /// Arti dalam bahasa Indonesia.
  final String arti;

  /// Catatan: jumlah pengulangan, sunnah atau wajib, dan sejenisnya.
  final String? catatan;

  /// Nomor surah kalau ini ayat Al-Qur'an.
  final int? surah;

  /// Nomor ayat kalau ini ayat Al-Qur'an. Null berarti satu surah penuh.
  final int? ayat;

  /// Mengambil teks Arab dari [QuranData] untuk ayat Al-Qur'an.
  ///
  /// Mengembalikan instance baru supaya nilai aslinya tidak ikut berubah.
  /// Kalau surah atau ayatnya tidak ditemukan, teks Arab tetap kosong dan
  /// halaman hanya menampilkan latin serta artinya. Itu lebih baik daripada
  /// menampilkan teks ayat yang salah.
  Bacaan dariQuran() {
    final s = surah;
    if (s == null) return this;

    final ayatList = QuranData.verses[s] ?? const <VerseInfo>[];
    final teks = ayat == null
        ? ayatList
            .map((v) => v.arabic.trim())
            .where((t) => t.isNotEmpty)
            .join(' ')
        : _satuAyat(ayatList, ayat!);

    if (teks.isEmpty) return this;
    return Bacaan(
      judul: judul,
      arab: teks,
      latin: latin,
      arti: arti,
      catatan: catatan,
      surah: s,
      ayat: ayat,
    );
  }

  static String _satuAyat(List<VerseInfo> list, int nomor) {
    for (final v in list) {
      if (v.number == nomor) return v.arabic.trim();
    }
    return '';
  }
}
