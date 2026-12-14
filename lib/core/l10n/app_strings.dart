/// Terjemahan untuk label antarmuka yang paling sering terlihat.
///
///belum semua teks aplikasi diterjemahkan; bagian yang belum punya padanan
/// tetap memakai Bahasa Indonesia. Menambah label baru cukup menambah getter
/// di sini lalu memakainya di widget.
library;

import 'terjemahan_map.dart';

class AppStrings {
  const AppStrings(this.bahasa);

  final String bahasa;

  bool get isEn => bahasa == 'en';

  /// Terjemahkan teks jika tersedia, jika tidak kembalikan teks asli.
  String terjemah(String teks) =>
      isEn ? (terjemahanInggris[teks] ?? teks) : teks;

  String get beranda => isEn ? 'Home' : 'Beranda';
  String get quran => isEn ? 'Quran' : 'Al-Qur\'an';
  String get jadwalShalat => isEn ? 'Prayer' : 'Jadwal Shalat';
  String get lainnya => isEn ? 'More' : 'Lainnya';
  String get pengaturan => isEn ? 'Settings' : 'Pengaturan';
  String get bahasaLabel => isEn ? 'Language' : 'Bahasa';
  String get bahasaIndonesia => 'Bahasa Indonesia';
  String get bahasaInggris => 'English';
  String get tampilan => isEn ? 'Appearance' : 'Tampilan';
  String get aksesCepat => isEn ? 'Quick Access' : 'Akses Cepat';
  String get lihatSemua => isEn ? 'See all' : 'Lihat semua';
  String get simpan => isEn ? 'Save' : 'Simpan';
  String get batal => isEn ? 'Cancel' : 'Batal';
  String get editProfil => isEn ? 'Edit Profile' : 'Edit Profil';
  String get keamananAkun => isEn ? 'Account Security' : 'Keamanan Akun';
  String get gantiKataSandi => isEn ? 'Change Password' : 'Ganti Kata Sandi';
  String get semuaFitur => isEn ? 'All Features' : 'Semua Fitur';

  // Judul dan subjudul halaman.
  String get semuaFiturSub => isEn
      ? 'Choose a category or explore everything'
      : 'Pilih kategori atau jelajahi semuanya';
  String get daftarSurah => isEn ? 'Surah List' : 'Daftar Surah';
  String get quranEyebrow => isEn ? '114 surah • 30 juz' : '114 surah • 30 juz';
  String get quranHeroTitle => isEn ? 'Quran' : 'Al-Qur\'an';
  String get quranHeroSub => isEn
      ? '"Guidance for a Life of Eternity"'
      : '"Petunjuk Hidup Sepanjang Masa"';
  String get kajianPage => isEn ? 'Lectures' : 'Kajian';
  String get kajianSub => isEn
      ? 'A collection of Islamic lectures and videos'
      : 'Kumpulan ceramah dan video kajian Islami';
  String get ceramahTersedia =>
      isEn ? 'lectures available' : 'ceramah tersedia';
  String get doaPage => isEn ? 'Prayers' : 'Doa';
  String get doaEyebrow =>
      isEn ? 'Daily Prayers Collection' : 'Kumpulan Doa Harian';
  String get tasbihPage => isEn ? 'Tasbih' : 'Tasbih';
  String get tasbihEyebrow => isEn ? 'Digital Remembrance' : 'Dzikir Digital';
  String get istiqamahPage => isEn ? 'Istiqamah' : 'Istiqamah';
  String get istiqamahEyebrow =>
      isEn ? 'Daily worship consistency' : 'Konsistensi ibadah harian';
  String get istiqamahSub => isEn
      ? 'Build good habits, one day at a time'
      : 'Bangun kebiasaan baik, satu hari demi satu hari';
  String get pencarianPage => isEn ? 'Global Search' : 'Pencarian Global';
  String get cari => isEn ? 'Search' : 'Cari';
  String get cariHint => isEn
      ? 'Search features, surah, or prayers...'
      : 'Cari fitur, surah, atau doa...';
  String get pengaturanSub => isEn
      ? 'Adjust the app to your needs'
      : 'Atur aplikasi sesuai kebutuhan Anda';
  String get tentangAplikasi => isEn ? 'About App' : 'Tentang Aplikasi';
  String get tentang => isEn ? 'About' : 'Tentang';
  String get lokasiPage => isEn ? 'Prayer Location' : 'Lokasi Shalat';
  String get pilihLokasi => isEn ? 'Select Location' : 'Pilih Lokasi';
  String get lokasiSub => isEn
      ? 'Prayer times follow this location'
      : 'Jadwal shalat mengikuti lokasi ini';
  String get panduanSholat => isEn ? 'Prayer Guide' : 'Panduan Sholat';
  String get panduanSub =>
      isEn ? 'Wudu and prayer steps' : 'Wudhu dan tata cara';
  String get ayatHariIni => isEn ? 'Verse of the Day' : 'Ayat Hari Ini';
  String get renunganSingkat =>
      isEn ? 'A short reflection for today' : 'Renungan singkat untuk hari ini';
  String get shalatBerikutnya => isEn ? 'Next prayer' : 'Sholat berikutnya';
  String get aturJadwal => isEn ? 'Set schedule' : 'Atur jadwal';
  String get lokasiAnda => isEn ? 'Your location' : 'Lokasi Anda';
  String get ibadahHariIni => isEn ? "Today's Worship" : 'Ibadah Hari Ini';
  String get sorotan => isEn ? 'Highlights' : 'Sorotan';
  String get pilihanHarimu =>
      isEn ? 'Picked for your day' : 'Pilihan untuk menemani harimu';

  String ringkasanFitur(int fitur, int kategori) => isEn
      ? '$fitur features in $kategori categories'
      : '$fitur fitur dalam $kategori kategori';

  String sapaanWaktu(int jam) {
    if (isEn) {
      if (jam < 11) return 'Good morning';
      if (jam < 15) return 'Good afternoon';
      if (jam < 18) return 'Good evening';
      return 'Good night';
    }
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String get berkah => isEn
      ? 'may your day be filled with blessings'
      : 'semoga harimu penuh berkah';

  String get sahabat => isEn ? 'Friend of Istiqamah' : 'Sahabat Istiqamah';
  String get assalamu => isEn ? "Peace be upon you" : "Assalamu'alaikum";
}
