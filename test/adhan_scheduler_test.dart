import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/prayer/presentation/adhan_alarm_page.dart';

/// Penjadwal adzan saat aplikasi terbuka.
///
/// Yang dijaga di sini adalah aturan "jangan berbunyi di luar waktu shalat".
/// Bug yang terjadi: jadwal dari Aladhan memakai zona lokasi, sementara
/// penjadwal dulu membandingkannya dengan `DateTime.now()` perangkat. Di luar
/// WIB (WITA/WIT, atau saat bepergian) adzan lalu muncul satu atau dua jam
/// lebih awal/terlambat.
void main() {
  group('menitDariWaktu', () {
    test('jam biasa dibaca', () {
      expect(AdhanScheduler.menitDariWaktu('12:15'), 12 * 60 + 15);
      expect(AdhanScheduler.menitDariWaktu('04:05'), 4 * 60 + 5);
    });

    test('sufiks zona dari Aladhan tidak merusak jam', () {
      expect(AdhanScheduler.menitDariWaktu('12:15 (WITA)'), 12 * 60 + 15);
    });

    test('jam tidak valid ditolak', () {
      expect(AdhanScheduler.menitDariWaktu('99:99'), isNull);
      expect(AdhanScheduler.menitDariWaktu('bukan jam'), isNull);
    });
  });

  group('waktuShalatTiba', () {
    final tepat = DateTime(2026, 1, 1, 12, 15);

    test('tepat pada jadwal', () {
      expect(AdhanScheduler.waktuShalatTiba(tepat, '12:15'), isTrue);
    });

    test('toleransi untuk tick timer yang telat', () {
      expect(
        AdhanScheduler.waktuShalatTiba(tepat.add(const Duration(minutes: 2)), '12:15'),
        isTrue,
      );
    });

    test('di luar jendela tidak membunyikan adzan', () {
      // Ini inti perbaikan: tidak boleh bunyi sebelum waktunya, dan tidak boleh
      // bunyi lagi lama setelah waktunya lewat.
      expect(
        AdhanScheduler.waktuShalatTiba(
            tepat.subtract(const Duration(minutes: 1)), '12:15'),
        isFalse,
      );
      expect(
        AdhanScheduler.waktuShalatTiba(
            tepat.add(const Duration(minutes: 3)), '12:15'),
        isFalse,
      );
    });

    test('jam yang bergeser tidak dianggap waktu shalat', () {
      // Simulasi bug lama: perangkat menunjukkan 13:15 padahal jadwal
      // Aladhan untuk zona lokasi adalah 12:15.
      expect(
        AdhanScheduler.waktuShalatTiba(DateTime(2026, 1, 1, 13, 15), '12:15'),
        isFalse,
      );
    });

    test('sufiks zona tetap dikenali', () {
      expect(
        AdhanScheduler.waktuShalatTiba(tepat, '12:15 (WIT)'),
        isTrue,
      );
    });
  });
}
