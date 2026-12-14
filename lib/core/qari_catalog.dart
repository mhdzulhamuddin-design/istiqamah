/// Katalog qari murottal.
///
/// Sebelumnya pemetaan nama qari ke ID CDN ditulis ulang di tiga tempat
/// (reader, daftar surah, dan halaman unduhan), dan dua di antaranya memakai
/// ID yang tidak ada di server:
///
///   - `ar.saudashuraim`  -> seharusnya `ar.saoodshuraym`
///   - `ar.maheralmuaiqly` -> seharusnya `ar.mahermuaiqly`
///
/// Keduanya selalu dijawab HTTP 403 oleh cdn.islamic.network, sehingga
/// pemutaran gagal dengan pesan "Periksa koneksi internet" padahal internet
/// baik-baik saja. Satu sumber kebenaran di file ini mencegah kesalahan yang
/// sama terulang lagi.
library;

/// Satu pilihan qari beserta lokasi berkasnya di dua CDN.
class QariInfo {
  const QariInfo({
    required this.label,
    required this.everyAyahId,
    this.quranComPath,
  });

  /// Nama yang ditampilkan di pengaturan & halaman unduhan.
  final String label;

  /// ID edisi di cdn.islamic.network (EveryAyah).
  final String everyAyahId;

  /// Folder cadangan di audio.qurancdn.com, null bila tidak tersedia.
  ///
  /// Format berkasnya berbeda dari EveryAyah: memakai nomor surah + ayat
  /// tiga digit (mis. `002255.mp3`), bukan nomor ayat global.
  final String? quranComPath;

  bool get hasBackup => quranComPath != null;

  /// URL berkas satu ayat di cdn.islamic.network.
  String everyAyahUrl(int bitrate, int globalAyah) =>
      'https://cdn.islamic.network/quran/audio/$bitrate/$everyAyahId/$globalAyah.mp3';

  /// URL cadangan di audio.qurancdn.com, null bila qari ini tidak punya.
  String? backupUrl(int surahId, int ayahInSurah) {
    final path = quranComPath;
    if (path == null) return null;
    final surah = surahId.toString().padLeft(3, '0');
    final ayah = ayahInSurah.toString().padLeft(3, '0');
    return 'https://audio.qurancdn.com/$path/mp3/$surah$ayah.mp3';
  }
}

/// Qari default, dipakai bila nama tidak dikenal.
const QariInfo defaultQari = QariInfo(
  label: 'Mishary Rashid Alafasy',
  everyAyahId: 'ar.alafasy',
  quranComPath: 'Alafasy',
);

/// Qari yang didukung aplikasi.
///
/// Urutan pertama dipakai sebagai fallback bila nama qari tidak dikenal.
const List<QariInfo> qariCatalog = [
  defaultQari,
  QariInfo(
    label: 'Abdul Basit',
    everyAyahId: 'ar.abdulbasitmurattal',
    quranComPath: 'AbdulBaset/Murattal',
  ),
  QariInfo(
    label: 'Saud Ash-Shuraim',
    everyAyahId: 'ar.saoodshuraym',
    quranComPath: 'Shuraym',
  ),
  QariInfo(
    // Maher belum tersedia di audio.qurancdn.com, jadi hanya CDN utama.
    label: 'Maher Al-Muaiqly',
    everyAyahId: 'ar.mahermuaiqly',
  ),
];

/// Cari qari berdasarkan nama tampilan. Selalu mengembalikan nilai.
QariInfo qariByLabel(String label) {
  for (final qari in qariCatalog) {
    if (qari.label == label) return qari;
  }
  return defaultQari;
}

/// Cari qari berdasarkan ID CDN, null bila tidak dikenal.
QariInfo? qariById(String id) {
  for (final qari in qariCatalog) {
    if (qari.everyAyahId == id) return qari;
  }
  return null;
}
