import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ikon bottom nav yang dipakai `AppBottomNav`.
const List<String> asetIkonNavigasi = <String>[
  'assets/icons/home.png',
  'assets/icons/quran.png',
  'assets/icons/minaret.png',
  'assets/icons/user.png',
];

/// Mengisi `ImageCache` dengan ikon navigasi SEBELUM halaman dipasang.
///
/// `pumpAndSettle()` tidak menunggu dekode gambar: di `flutter test`,
/// `Image.asset` tetap berada pada frame `null` karena `ui.instantiateImageCodec`
/// perlu berjalan di zone async sungguhan lewat [WidgetTester.runAsync].
/// Tanpa ini, ikon navigasi kosong di seluruh pratinjau.
///
/// Fungsi ini sengaja memasang widget minimal dulu dan harus dipanggil
/// SEBELUM `pumpWidget` halaman. Kalau `runAsync` dijalankan selagi halaman
/// dengan iklan aktif, `loadBannerAd` yang tidak punya implementasi di tes
/// akan dilempar sebagai galat tak tertangani oleh framework tes.
Future<void> muatIkonNavigasi(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
  final context = tester.element(find.byType(MaterialApp).first);

  await tester.runAsync(() async {
    for (final aset in asetIkonNavigasi) {
      await precacheImage(AssetImage(aset), context);
    }
  });
}
