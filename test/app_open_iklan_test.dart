import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/ads/layanan_app_open.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Aturan kapan App Open Ad boleh ditampilkan.
///
/// Kebijakan yang diuji di sini: **iklan pembuka muncul setiap kali aplikasi
/// dibuka** — termasuk pembukaan pertama, dan termasuk ketika pengguna
/// sebentar berpindah aplikasi lalu kembali.
///
/// Yang tetap dijaga adalah jeda anti-ganda: dua iklannya tidak boleh tayang
/// dalam hitungan detik yang sama, karena itu biasanya akibat event
/// siklus hidup yang terpicu dua kali, bukan oleh dua pembukaan yang nyata.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('kebijakan: setiap pembukaan menampilkan iklan', () {
    test('iklan tidak dilewati pada pembukaan pertama', () {
      expect(
        LayananAppOpen.tampilkanPadaPelancaranPertama,
        isTrue,
        reason: 'iklan pembuka harus muncul juga saat aplikasi baru pertama '
            'dibuka. Kalau ini false, ada aturan yang melewatinya.',
      );
    });

    test('tidak ada jeda berjam-jam antar tayangan', () {
      // Ini yang membedakan "setiap kali dibuka" dari "sekali sehari".
      // Dengan jeda 4 jam, pengguna yang membuka aplikasi lima kali sehari
      // hanya melihat iklan sekali.
      expect(
        LayananAppOpen.jedaAntarTayangan,
        lessThan(const Duration(minutes: 5)),
        reason: 'jeda antar tayangan yang panjang membuat iklannya nyaris '
            'tidak pernah muncul lagi setelah tayangan pertama.',
      );
    });

    test('tidak ada syarat lama di latar belakang', () {
      // Pengguna yang sebentar berpindah aplikasi lalu kembali tetap harus
      // mendapat iklannya.
      expect(
        LayananAppOpen.jedaDiLatarBelakang,
        lessThanOrEqualTo(Duration.zero),
      );
    });
  });

  group('jeda anti-ganda', () {
    test('iklan kedua ditolak kalau jeda anti-ganda belum habis', () async {
      // Tandai bahwa iklan baru saja ditampilkan.
      SharedPreferences.setMockInitialValues(<String, Object>{
        'iklan_app_open_terakhir':
            DateTime.now().millisecondsSinceEpoch,
      });

      final boleh = await LayananAppOpen.instance.jedaSudahHabis();
      expect(
        boleh,
        isFalse,
        reason: 'dua iklannya tidak boleh tayang dalam hitungan detik yang '
            'sama, karena itu bukan dua pembukaan yang nyata.',
      );
    });

    test('iklan boleh lagi setelah jeda anti-ganda lewat', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'iklan_app_open_terakhir': DateTime.now()
            .subtract(LayananAppOpen.jedaAntarTayangan + const Duration(seconds: 5))
            .millisecondsSinceEpoch,
      });

      final boleh = await LayananAppOpen.instance.jedaSudahHabis();
      expect(boleh, isTrue);
    });

    test('belum pernah tayang berarti jeda sudah habis', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final boleh = await LayananAppOpen.instance.jedaSudahHabis();
      expect(boleh, isTrue);
    });
  });

  group('pencatatan pembukaan', () {
    test('tercatat sebagai pembukaan pertama hanya sekali', () async {
      final pertama = await LayananAppOpen.instance.catatPembukaan();
      expect(
        pertama,
        isTrue,
        reason: 'pembukaan pertama harus ditandai, supaya aturan '
            '"lewati pembukaan pertama" bisa dipakai kalau kebijakan diubah '
            'nanti.',
      );

      final kedua = await LayananAppOpen.instance.catatPembukaan();
      expect(kedua, isFalse, reason: 'pembukaan kedua bukan lagi yang pertama');
    });

    test('pencatatan tidak bergantung pada iklan berhasil dimuat', () async {
      // Ini yang membuat pencatatan dipisah dari pemuatan. Kalau digabung,
      // pada perangkat tanpa Google Play Services penandainya tidak pernah
      // terisi dan aturan "lewati pembukaan pertama" berlaku pada pembukaan
      // kedua - persis kebalikannya.
      //
      // Di lingkungan tes, plugin AdMob tidak pernah mengembalikan iklan.
      // Kalau pencatatan masih bekerja, berarti ia benar-benar tidak
      // bergantung pada iklan.
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final pertama = await LayananAppOpen.instance.catatPembukaan();
      expect(pertama, isTrue);

      final kedua = await LayananAppOpen.instance.catatPembukaan();
      expect(
        kedua,
        isFalse,
        reason: 'pencatatan harus bertahan meskipun tidak ada iklan yang '
            'pernah dimuat.',
      );
    });
  });
}
