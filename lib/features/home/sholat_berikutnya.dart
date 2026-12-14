/// Perhitungan waktu sholat berikutnya, dipakai kartu sapaan di beranda.
///
/// Sengaja dipisah dari widget supaya bisa diuji tanpa database dan tanpa
/// pump frame. Semua fungsi di sini murni: masukannya map waktu dan jam
/// sekarang, keluarannya teks atau [_SholatBerikutnya]. Tidak ada jam
/// internal yang dipanggil diam-diam, jadi hasilnya selalu bisa ditebak.
class SholatBerikutnya {
  const SholatBerikutnya({
    required this.nama,
    required this.jam,
    required this.sisa,
  });

  /// Nama waktu sholat, mis. "Ashar".
  final String nama;

  /// Jam sholat dalam format "HH:mm" seperti yang dipakai map waktu.
  final String jam;

  /// Sisa waktu menujuzersolat tersebut.
  final Duration sisa;

  /// Sisa waktu dalam bahasa manusia, mis. "2 jam 12 menit".
  ///
  /// Sengaja tidak pakai singular untuk semua bentuk karena "1 jam 1 menit"
  /// jauh lebih enak dibaca daripada "1 jam 1 menit" dengan aturan jam yang
  /// salah.
  String get sisaTerbaca {
    final jam = sisa.inHours;
    final menit = sisa.inMinutes.remainder(60);

    if (jam <= 0) {
      if (menit <= 1) return 'sebentar lagi';
      return '$menit menit lagi';
    }
    if (menit == 0) return '$jam jam lagi';
    return '$jam jam $menit menit lagi';
  }

  /// Versi pendek untuk bar sempit di kartu sapaan.
  ///
  /// "1 jam 52 menit lagi" tidak muat bersebelahan dengan nama sholat dan jam,
  /// sehingga terpotong ellipsis. Bentuk pendek ini menjaga informasinya tetap
  /// utuh tanpa memaksa pengguna menebak sisa waktu.
  String get sisaSingkat {
    final jam = sisa.inHours;
    final menit = sisa.inMinutes.remainder(60);

    if (jam <= 0) {
      if (menit <= 1) return 'sebentar lagi';
      return '${menit}m lagi';
    }
    if (menit == 0) return '${jam}j lagi';
    return '${jam}j ${menit}m lagi';
  }
}

/// Urutan waktu sholat. Sengaja ditulis ulang di sini supaya utilitas ini
/// tidak bergantung pada model database, dan supaya urutannya bisa diuji
/// tanpa mengimpor apa pun.
const List<String> _urutanWaktu = [
  'Subuh',
  'Dzuhur',
  'Ashar',
  'Maghrib',
  'Isya',
];

/// Menentukan waktu sholat berikutnya setelah [sekarang].
///
/// Mengembalikan null kalau:
///
/// * map [times] kosong, yaitu jadwal hari ini belum dimuat; atau
/// * semua waktu sudah lewat, yaitu sudah lewat waktu Isya. Dalam kasus
///   terakhir pemanggil sebaiknya merujuk ke Subuh esok hari, tapi itu
///   keputusan tampilan, bukan hasil perhitungan.
///
/// Format nilai waktu harus "HH:mm". Nilai yang tidak bisa dibaca
/// diabaikan satu per satu, bukan menggagalkan seluruh perhitungan, karena
/// satu baris rusak tidak boleh membuat kartu sapaan kosong.
SholatBerikutnya? hitungSholatBerikutnya(
  Map<String, String> times,
  DateTime sekarang,
) {
  for (final nama in _urutanWaktu) {
    final mentah = times[nama];
    if (mentah == null || mentah.isEmpty) continue;

    // Tanggal diambil dari [sekarang], bukan dari jam sistem. Kalau memakai
    // DateTime.now() di sini, hasilnya jadi bergantung pada tanggal nyata
    // sehingga tesnya tidak bisa pakai waktu tetap.
    final waktu = _parse(mentah, sekarang);
    if (waktu == null) continue;

    if (waktu.isAfter(sekarang)) {
      return SholatBerikutnya(
        nama: nama,
        jam: mentah,
        sisa: waktu.difference(sekarang),
      );
    }
  }
  return null;
}

/// Mengubah "HH:mm" jadi DateTime pada hari yang sama dengan [acuan], atau
/// null kalau formatnya bukan jam yang benar.
DateTime? _parse(String nilai, DateTime acuan) {
  final bagian = nilai.split(':');
  if (bagian.length < 2) return null;

  final jam = int.tryParse(bagian[0]);
  final menit = int.tryParse(bagian[1]);
  if (jam == null || menit == null) return null;
  if (jam < 0 || jam > 23 || menit < 0 || menit > 59) return null;

  return DateTime(acuan.year, acuan.month, acuan.day, jam, menit);
}
