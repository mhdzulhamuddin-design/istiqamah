import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/prayer/services/prayer_notification_service.dart';

/// Notifikasi ayat pagi dan malam memakai ayat yang berbeda dan bergilir.
void main() {
  test('indeks ayat maju satu setiap hari', () {
    final awal = DateTime(2026, 1, 1);
    expect(PrayerNotificationService.indeksAyat(awal), 0);
    expect(
      PrayerNotificationService.indeksAyat(awal.add(const Duration(days: 1))),
      1,
    );
  });

  test('indeks ayat kembali ke awal setelah satu siklus', () {
    final awal = DateTime(2026, 1, 1);
    expect(
      PrayerNotificationService.indeksAyat(awal.add(const Duration(days: 12))),
      0,
    );
  });

  test('notifikasi malam memakai ayat yang berbeda dari pagi', () {
    final hari = DateTime(2026, 11, 23);
    final pagi = PrayerNotificationService.indeksAyat(hari);
    final malam = PrayerNotificationService.indeksAyat(hari, offset: 6);
    expect(malam, isNot(pagi));
  });
}
