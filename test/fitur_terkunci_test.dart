import 'package:flutter_test/flutter_test.dart';

import 'package:quranku/core/auth/fitur_terkunci.dart';

/// Aturan fitur terkunci.
///
/// Tes ini mengunci keputusan desain yang mudah dilanggar tanpa disadar:
/// daftar fitur yang dikunci harus tetap sempit. Menambah nama fitur baru
/// kelihatannya sepele, tapi kalau yang ditambah adalah penulisan otomatis,
/// aplikasi ikut rusak tanpa ada tombol yang bisa diklik pengguna.
void main() {
  group('daftar fitur terkunci', () {
    test('hanya memuat fitur yang memang ada aksinya', () {
      for (final fitur in kFiturButuhAkun) {
        expect(
          kNamaFitur.containsKey(fitur),
          isTrue,
          reason: 'fitur "$fitur" tidak punya nama untuk ditampilkan ke '
              'pengguna, jadi pesan dialognya akan memunculkan kode internal',
        );
      }
    });

    test('riwayat baca dan statistik TIDAK dikunci', () {
      // Keduanya ditulis atau dibaca otomatis. Menguncinya membuat pengguna
      // membaca Al-Qur'an tanpa hasil, dan statistikPrayerTracker tidak
      // pernah bertambah.
      expect(kFiturButuhAkun.contains('riwayat-baca'), isFalse);
      expect(kFiturButuhAkun.contains('statistik-sholat'), isFalse);
    });

    test('daftar tidak terlalu besar', () {
      // Fitur inti aplikasi harus tetap bisa dipakai tanpa akun. Kalau daftar
      // ini tumbuh melewati tiga entri, itu tanda ada fitur yang dikunci
      // tanpa alasan yang tepat.
      expect(
        kFiturButuhAkun.length,
        lessThanOrEqualTo(3),
        reason: 'hampir semua fitur tidak boleh dikunci',
      );
    });

    test('nama fitur tidak kosong', () {
      for (final entry in kNamaFitur.entries) {
        expect(
          entry.value.trim(),
          isNotEmpty,
          reason: 'fitur ${entry.key} punya nama kosong',
        );
      }
    });
  });
}