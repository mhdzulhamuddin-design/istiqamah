/// Konfigurasi API jadwal shalat (Aladhan) agar sama dengan aplikasi
/// Indonesia lain (Bimas Islam Kemenag, Muslim Pro setelan Indonesia, dll).
///
/// Standar Indonesia = KEMENAG RI: Subuh 20 derajat, Isya 18 derajat,
/// madzhab Syafi'i untuk Ashar.
///
/// [methodVersion] WAJIB dinaikkan setiap kali metode berubah agar cache
/// jadwal lama (metode berbeda) tidak dipakai untuk adzan/pengingat.
class PrayerApiConfig {
  PrayerApiConfig._();

  /// 20 = Kementerian Agama Republik Indonesia (Subuh 20°, Isya 18°).
  static const int method = 20;

  /// Nama metode untuk ditampilkan di UI.
  static const String methodName = 'Kemenag RI';

  /// 0 = Syafi'i (standar Indonesia), 1 = Hanafi.
  static const int school = 0;

  /// Versi metode. Cache dengan versi berbeda dianggap kedaluwarsa.
  static const int methodVersion = 2;

  static String timingsUrl(double latitude, double longitude, int timestamp) {
    final zona = timezoneUntukKoordinat(latitude, longitude);
    return 'https://api.aladhan.com/v1/timings/$timestamp'
        '?latitude=$latitude&longitude=$longitude'
        '&method=$method&school=$school'
        '&timezone=${Uri.encodeQueryComponent(zona)}';
  }

  /// Tentukan zona IANA dari koordinat lokasi yang dipilih.
  ///
  /// Untuk Indonesia dipakai batas bujur WIB/WITA/WIT. Ini yang dipakai baik
  /// oleh API maupun oleh penjadwal notifikasi, supaya jam dinding yang
  /// ditampilkan dan jam alarm selalu konsisten. Di luar Indonesia dipakai
  /// perkiraan UTC dari bujur (Etc/GMT memakai tanda terbalik).
  static String timezoneUntukKoordinat(double latitude, double longitude) {
    final diIndonesia =
        latitude >= -11 && latitude <= 6 && longitude >= 95 && longitude <= 141;
    if (diIndonesia) {
      if (longitude >= 127.5) return 'Asia/Jayapura'; // WIT
      if (longitude >= 112.5) return 'Asia/Makassar'; // WITA
      return 'Asia/Jakarta'; // WIB
    }
    final jam = (longitude / 15).round().clamp(-12, 14);
    if (jam == 0) return 'UTC';
    return 'Etc/GMT${jam > 0 ? '-' : '+'}${jam.abs()}';
  }
}
