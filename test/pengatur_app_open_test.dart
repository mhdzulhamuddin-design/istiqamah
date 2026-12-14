import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/ads/layanan_app_open.dart';
import 'package:quranku/features/ads/pengatur_app_open.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Perilaku `PengaturAppOpen` saat siklus hidup aplikasi berubah.
///
/// Yang diuji di sini adalah bug yang sudah terjadi sekali di perangkat:
/// transisi splash ke beranda memicu event `resumed`, dan itu memicu
/// **percobaan kedua** untuk menampilkan iklan. Karena penanda "pembukaan
/// pertama" sudah dipakai oleh percobaan pertama, aturan lewati pembukaan
/// pertama justru tidak berlaku — dan iklannya tetap muncul di detik pertama
/// setelah pemasangan.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    LayananAppOpen.instance.resetPenghitung();
  });

  Future<void> pumpPengatur(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PengaturAppOpen(child: SizedBox.shrink()),
      ),
    );
    // Post-frame callback yang memanggil [LayananAppOpen.muat] berjalan di
    // frame pertama.
    await tester.pump();
  }

  /// Pump cukup lama untuk semua jeda di dalam [_mungkinTampilkan] selesai.
  ///
  /// Ada tiga jeda yang harus tercakup: menunggu penanda splash selesai
  /// (maksimal 10 detik), jeda transisi 600 milidetik, dan
  /// [LayananAppOpen.tungguSiap] yang menunggu iklan siap (maksimal 8 detik).
  ///
  /// Satu kali pump dengan jeda besar hanya menjalankan satu penundaan, karena
  /// penundaan berikutnya dijadwalkan ulang dari waktu yang sudah maju. Karena
  /// itu pompa berulang kali.
  ///
  /// Kalau tidak dipompa sampai habis, Flutter menganggap ada timer yang
  /// menggantung dan tesnya gagal.
  Future<void> pumpSepenuhnya(WidgetTester tester) async {
    for (var i = 0; i < 150; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('resumed saat startup tidak memicu percobaan kedua',
      (tester) async {
    await pumpPengatur(tester);

    // Percobaan pertama: dari [initState], saat aplikasi baru dibuka.
    expect(
      LayananAppOpen.instance.percobaanTampil,
      1,
      reason: 'pembukaan aplikasi harus menghasilkan satu percobaan.',
    );

    // Transisi splash ke beranda: `inactive` lalu `resumed`, tanpa `paused`
    // sebelumnya. Ini BUKAN kembalinya pengguna dari aplikasi lain.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    await pumpSepenuhnya(tester);

    expect(
      LayananAppOpen.instance.percobaanTampil,
      1,
      reason: 'event resumed saat startup tidak boleh memicu percobaan '
          'penampilan tambahan. Kalau angka ini naik, aturan "lewati '
          'pembukaan pertama" ditembus oleh percobaan kedua.',
    );
  });

  testWidgets('kembali dari latar belakang memicu percobaan baru',
      (tester) async {
    await pumpPengatur(tester);
    final sebelum = LayananAppOpen.instance.percobaanTampil;

    // Pengguna menekan tombol Home lalu kembali ke aplikasi.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    await pumpSepenuhnya(tester);

    expect(
      LayananAppOpen.instance.percobaanTampil,
      sebelum + 1,
      reason: 'kembalinya pengguna dari latar belakang harus tetap bisa '
          'menampilkan iklan.',
    );
  });

  testWidgets('waktu latar belakang tidak tertimpa saat aplikasi kembali',
      (tester) async {
    await pumpPengatur(tester);

    // Aplikasi masuk latar belakang.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final saatMasuk = LayananAppOpen.instance.terakhirDiLatarBelakang;
    expect(saatMasuk, isNotNull);

    // Waktu sengaja dimajukan. Tanpa itu, dua pemanggilan `DateTime.now()`
    // jatuh di milidetik yang sama dan tesnya akan lulus walau timestampnya
    // ditimpa — persis bug yang diuji ini.
    await tester.pump(const Duration(minutes: 5));

    // Android mengirim `hidden` juga saat aplikasi KEMBALI, tepat sebelum
    // `resumed`. Kalau timestamp ditulis ulang di situ, durasi latar belakang
    // jadi terukur 0 milidetik dan aturan jeda selalu menolak — artinya
    // iklan pembuka tidak akan pernah muncul sama sekali.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(
      LayananAppOpen.instance.terakhirDiLatarBelakang,
      saatMasuk,
      reason: 'waktu masuk latar belakang tidak boleh tertimpa saat aplikasi '
          'kembali. Kalau tertimpa, durasinya jadi 0 dan iklannya tidak akan '
          'pernah muncul.',
    );

    await pumpSepenuhnya(tester);
  });
}
