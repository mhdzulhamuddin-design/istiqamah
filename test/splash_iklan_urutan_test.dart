import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/splash_state.dart';
import 'package:quranku/features/ads/layanan_app_open.dart';
import 'package:quranku/features/ads/pengatur_app_open.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Urutan layar splash dan iklan pembuka.
///
/// Urutan yang dikehendaki: **iklan pembuka dulu, baru layar splash**.
///
/// Ini butuh koordinasi, bukan sekadar penundaan. Tanpa itu, timer splash
/// berjalan di belakang layar iklan, splash-nya selesai tanpa pernah terlihat,
/// dan yang muncul setelah iklan ditutup adalah beranda - bukan splash.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    LayananAppOpen.instance.resetSemuaPenghitung();
    SplashState.reset();
  });

  Future<void> pumpPengatur(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PengaturAppOpen(child: SizedBox.shrink()),
      ),
    );
    await tester.pump();
  }

  /// Pump cukup lama untuk semua jeda selesai.
  Future<void> pumpSepenuhnya(WidgetTester tester) async {
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('iklan tidak menunggu splash selesai', (tester) async {
    await pumpPengatur(tester);

    // Splash belum selesai, tapi iklannya tidak boleh ikut menunggu. Kalau
    // iklannya menunggu splash, urutannya jadi splash dulu - yang itu
    // kebalikan dari yang diminta.
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      LayananAppOpen.instance.siapDitampilkan,
      1,
      reason: 'iklan harus siap tampil tanpa menunggu splash selesai. Kalau '
          'nilainya nol, iklannya masih ikut menunggu splash.',
    );

    // Timer yang masih berjalan (penunggu iklan siap) harus dikuras sebelum
    // tes selesai, kalau tidak Flutter menganggap ada timer menggantung.
    await pumpSepenuhnya(tester);
  });

  testWidgets('fase iklan ditandai selesai setelah alurnya selesai',
      (tester) async {
    await pumpPengatur(tester);
    expect(
      SplashState.iklanSelesai.value,
      isFalse,
      reason: 'fase iklan belum selesai sebelum alurnya berjalan.',
    );

    await pumpSepenuhnya(tester);

    // Di lingkungan pengujian iklannya tidak pernah termuat, jadi alur berakhir
    // di jalur "tidak siap" - yang juga menandai fase selesai.
    expect(
      SplashState.iklanSelesai.value,
      isTrue,
      reason: 'fase iklan harus ditandai selesai di semua jalur, supaya splash '
          'tidak menunggu sesuatu yang tidak akan terjadi.',
    );
  });

  testWidgets('penanda fase diSet ulang setiap aplikasi dibuka',
      (tester) async {
    // Sesi sebelumnya meninggalkan fase iklan selesai. Kalau tidak diSet ulang,
    // splash berikutnya akan langsung berpindah tanpa menunggu, dan urutannya
    // jadi tidak sinkron.
    SplashState.iklanSelesai.value = true;

    await pumpPengatur(tester);

    expect(
      SplashState.iklanSelesai.value,
      isFalse,
      reason: 'penanda fase harus diSet ulang setiap aplikasi dibuka.',
    );

    await pumpSepenuhnya(tester);
  });
}
