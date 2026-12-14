import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/prayer/data/prayer_api_config.dart';

/// Zona jadwal dan zona alarm harus berasal dari lokasi yang dipilih.
void main() {
  test('koordinat Indonesia dipetakan ke tiga zona waktu resmi', () {
    expect(
      PrayerApiConfig.timezoneUntukKoordinat(-6.2088, 106.8456),
      'Asia/Jakarta',
    );
    expect(
      PrayerApiConfig.timezoneUntukKoordinat(-5.1400, 119.4300),
      'Asia/Makassar',
    );
    expect(
      PrayerApiConfig.timezoneUntukKoordinat(-2.5400, 140.7000),
      'Asia/Jayapura',
    );
  });

  test('koordinat luar negeri memakai UTC perkiraan dari bujur', () {
    expect(PrayerApiConfig.timezoneUntukKoordinat(51.5, -0.12), 'UTC');
    expect(
      PrayerApiConfig.timezoneUntukKoordinat(21.4, 39.8),
      'Etc/GMT-3',
    );
  });

  test('URL Aladhan menyertakan zona lokasi', () {
    final url = PrayerApiConfig.timingsUrl(-5.14, 119.43, 1700000000);
    expect(url, contains('timezone=Asia%2FMakassar'));
    expect(url, contains('method=20'));
  });
}
