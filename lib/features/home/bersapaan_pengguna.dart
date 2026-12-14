/// Penentuan nama yang ditampilkan di beranda.
///
/// Dipisah dari widget supaya bisa diuji tanpa membangun halaman. Fungsi di
/// sini tidak menyentuh Firebase maupun Flutter, hanya memutuskan teks dari
/// dua nilai yang sudah diambil dari [User]: nama profil dan email.
library;

/// Nama yang layak ditampilkan di hero, atau null kalau tidak ada.
///
/// Urutan pilihannya disengaja:
///
///  1. Nama profil dari Google, kalau ada. Itu nama yang ingin dipanggil
///     orang, jadi paling tepat ditampilkan.
///  2. Bagian email sebelum '@', kalau ada. Untuk akun yang dibuat dengan
///     email saja tidak ada nama profil, jadi ini satu-satunya identitas
///     yang tersedia.
///
/// Kalau keduanya tidak ada, hasilnya null dan pemanggil tidak menampilkan
/// baris nama sama sekali. Menampilkan "Pengguna" sebagai gantian lebih buruk
/// daripada tidak menampilkan apa pun: itu terlihat seperti nilai yang lupa
/// diisi, bukan seperti pilihan desain.
String? pilihNamaTampil({String? namaGoogle, String? email}) {
  final nama = namaGoogle?.trim();
  if (nama != null && nama.isNotEmpty) return nama;

  final alamat = email?.trim();
  if (alamat != null && alamat.contains('@')) {
    return rapikanNama(alamat.split('@').first);
  }
  return null;
}

/// Memecah nama menjadi kata-kata.
///
/// Pemecahannya sama di mana pun nama ditampilkan, jadi sapaan di beranda dan
/// huruf awal di avatar kartu akun selalu konsisten.
///
/// Pemisah yang diakui: spasi, titik, garis bawah, tanda hubung, dan angka.
/// Angka ikut karena nama yang ditulis sebagai "Muhammad2" atau "user123"
/// akan terlihat seperti nama variabel kalau tidak dipisah.
///
/// Spasi juga masuk daftar pemisah, karena nama yang ditulis pengguna sebagai
/// "Muhammad  Zulhamuddin" akan terlihat aneh kalau spasi ganda dibiarkan.
List<String> kataDariNama(String mentah) =>
    mentah.split(RegExp(r'[\s._\-+0-9]+')).where((b) => b.isNotEmpty).toList();

/// Mengubah "muhammad.zulh.amuddin" menjadi "Muhammad Zulh Amuddin".
///
/// Bagian sebelum '@' sering berupa nama yang dipisah titik, garis bawah,
/// atau angka. Ditampilkan apa adanya jadi terlihat seperti nama variabel,
/// bukan nama orang.
///
/// Pemecahannya sengaja konservatif: hanya mengganti tanda pemisah dengan
/// spasi, menghapus angka, dan menkapitalkan awal setiap kata. Tidak ada
/// upaya menebak mana yang nama depan dan mana yang nama belakang, tebakan
/// seperti itu lebih sering salah daripada benar.
String rapikanNama(String mentah) {
  final bagian = kataDariNama(mentah);
  if (bagian.isEmpty) return mentah;
  return bagian
      .map((b) => b[0].toUpperCase() + b.substring(1).toLowerCase())
      .join(' ');
}
