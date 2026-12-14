/// Membersihkan teks terjemahan ayat sebelum ditampilkan.
///
/// Terjemahan di asset memuat nomor catatan kaki dari cetakan resmi Kementerian
/// Agama. Saat teks diubah dari tata letak cetak menjadi teks biasa, nomor itu
/// ikut masuk ke dalam kalimat dan tidak pernah dibuang, sehingga pengguna
/// membaca hal seperti:
///
///     "...dan menginfakkan6) sebagian rezeki..."
///
/// Total ada 601 ayat. Pada setiap ayat itu, nomor catatan kaki membuat kurung
/// penutupnya tidak berpasangan. QS 2:3 hanya punya satu kurung buka tapi dua
/// kurung tutup.
///
/// Dua langkah pembersihan
/// -----------------------
///
/// 1. Buang nomor catatan kaki, sisakan kurung penutupnya. Teks
///    "(Sesungguhnya orang-orang kafir,8)" menjadi "(Sesungguhnya
///    orang-orang kafir)".
/// 2. Buang kurung penutup yatim, yaitu kurung tutup yang tidak punya kurung
///    buka yang belum tertutup. Pada QS 2:3 kurung buka di "(Yaitu)" sudah
///    tertutup, sehingga "6)" adalah kurung yatim dan dibuang. Hasilnya
///    "...dan menginfakkan sebagian rezeki...".
///
/// Langkah kedua tidak merusak apa pun: hanya kurung tutup yang memang sudah
/// rusak sebelum fungsi ini dipanggil. Semua kurung yang berpasangan tetap utuh.
library;

final RegExp _nomorCatatanKaki = RegExp(r',?\d{1,4}\)');

/// Mengembalikan [teks] tanpa nomor catatan kaki dan tanpa kurung yatim.
///
/// Aman dipanggil berkali-kali: pada teks yang sudah bersih, hasilnya sama
/// dengan masukannya.
String normalisasiTerjemahan(String teks) {
  if (teks.isEmpty) return teks;

  // Langkah 1: buang nomor catatan kaki, sisakan kurung penutupnya.
  final tanpaNomor = teks.replaceAll(_nomorCatatanKaki, ')');

  // Langkah 2: buang kurung penutup yang tidak punya pasangan buka.
  final penyusun = StringBuffer();
  var jumlahTerbuka = 0;

  for (final kode in tanpaNomor.runes) {
    if (kode == 0x28) {
      jumlahTerbuka++;
    } else if (kode == 0x29) {
      if (jumlahTerbuka == 0) continue;
      jumlahTerbuka--;
    }
    penyusun.writeCharCode(kode);
  }

  // Menghapus kurung yatim dan nomornya bisa menyisakan dua spasi berturut-turut,
  // misalnya "dan menginfakkan6) sebagian" menjadi "menginfakkan  sebagian".
  // Teks terjemahan tidak bergantung pada spasi ganda, jadi dirapatkan.
  return penyusun.toString().replaceAll(_spasiGanda, ' ');
}

final RegExp _spasiGanda = RegExp(r'  +');
