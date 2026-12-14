import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/ads/bawah_navigasi_dengan_iklan.dart';
import 'package:quranku/features/ads/banner_iklan.dart';
import 'package:quranku/shared/widgets/app_bottom_nav.dart';

/// Banner yang menumpang di atas tab bar.
///
/// Yang dijaga di sini: banner harus DI ATAS navigasi, bukan di bawahnya.
/// Posisi di bawah membuat banner menutupi label ikon dan tombol navigasi
/// sistem, dan itu membuat aplikasi terasa rusak - bukan sekadar beriklan.
void main() {
  testWidgets('banner berada di atas tab bar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BawahNavigasiDenganIklan(currentIndex: 0),
        ),
      ),
    );
    await tester.pump();

    // Posisi vertikal tidak bisa dipakai di sini: di lingkungan pengujian
    // iklannya tidak pernah termuat, jadi banner-nya tinggi nol dan
    // letaknya sama dengan tab bar.
    //
    // Yang diperiksa adalah urutannya di pohon widget, dan itu yang
    // menentukan saat iklannya sungguhan termuat.
    final column = tester.widget<Column>(
      find
          .descendant(
            of: find.byType(BawahNavigasiDenganIklan),
            matching: find.byType(Column),
          )
          .first,
    );

    final urutan = column.children
        .whereType<Widget>()
        .map((w) => w.runtimeType)
        .toList();

    expect(
      urutan,
      containsAllInOrder([BannerIklan, AppBottomNav]),
      reason: 'banner harus anak pertama, tab bar anak kedua. Urutannya '
          'salah kalau tidak, banner akan menutupi navigasi.',
    );
  });

  testWidgets('banner tidak menghitung batas sistem sendiri', (tester) async {
    // SafeArea di dalam banner akan menghitung ulang inset tombol navigasi
    // sistem. Karena `AppBottomNav` juga memakainya, keduanya bertumpuk dan
    // muncul ruang kosong di antara banner dan tab bar.
    //
    // Bentuknya tidak bisa diperiksa dari pohon widget: di lingkungan
    // pengujian iklannya tidak pernah termuat, jadi banner yang dibangun
    // hanyalah `SizedBox.shrink()` dan tidak ada SafeArea-nya sama sekali.
    // Yang bisa diperiksa adalah keputusannya.
    expect(
      const BannerIklan().terapkanBatasSistem,
      isFalse,
      reason: 'banner tidak boleh menghitung batas sistem sendiri. Jarak aman '
          'terhadap tombol sistem diurus oleh ListView (di dalam isi halaman) '
          'atau AppBottomNav (di atas tab bar).',
    );
  });

  testWidgets('tab bar tetap utuh dan tidak tertutup', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: BawahNavigasiDenganIklan(currentIndex: 0),
        ),
      ),
    );
    await tester.pump();

    // Kalau banner menimpa navigasi, label ikonnya tidak bisa diketuk.
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Al-Qur\'an'), findsOneWidget);
    expect(find.text('Jadwal Shalat'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
  });

  testWidgets('ikon berasal dari aset lokal', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(currentIndex: 0),
        ),
      ),
    );
    await tester.pump();

    final daftarAset = tester
        .widgetList<Image>(find.byType(Image))
        .map((gambar) => (gambar.image as AssetImage).assetName)
        .toSet();

    for (final nama in ['home.png', 'quran.png', 'minaret.png', 'user.png']) {
      expect(
        daftarAset,
        contains('assets/icons/$nama'),
        reason: 'tab "$nama" harus memakai ikon dari assets/icons. '
            'Ikon aset tidak ikut terwarnai oleh IconTheme NavigationBar, '
            'jadi warnanya diatur lewat ColorFilter di AppBottomNav.',
      );
    }
  });
}
