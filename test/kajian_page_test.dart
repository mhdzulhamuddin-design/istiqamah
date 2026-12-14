import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/features/video/kajian_page.dart';
import 'package:quranku/features/video/video_kajian_section.dart';

/// Halaman Kajian adalah pintu penuh untuk seluruh ceramah. Yang dijaga di
/// sini: daftar tampil lengkap, filter bekerja, dan fiturnya bisa ditemukan
/// lewat registry (Semua Fitur + pencarian global).
Widget _bangunAplikasi() => MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: '/kajian',
        routes: [
          GoRoute(
            path: '/kajian',
            builder: (_, __) => const KajianPage(muatTerbaru: false),
          ),
        ],
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Hindarkan test dari unduhan thumbnail jaringan. Fallback gradien sudah
    // diuji lewat widget itu sendiri; yang penting di sini adalah daftar.
    for (final video in daftarKajianVideo) {
      KajianVideo.tandaiGagal(video.thumbnail);
    }
  });

  testWidgets('halaman kajian menampilkan seluruh ceramah', (tester) async {
    // Permukaan tinggi supaya ke-12 kartu ikut terbangun; ListView normalnya
    // membangun anak secara malas sesuai tinggi layar.
    await tester.binding.setSurfaceSize(const Size(800, 8000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_bangunAplikasi());
    await tester.pump();

    expect(find.text('Kajian'), findsWidgets);
    expect(find.text(daftarKajianVideo.first.judulTampil), findsOneWidget);
    expect(find.text(daftarKajianVideo.last.judulTampil), findsOneWidget);
  });

  testWidgets('filter kategori menyaring daftar ceramah', (tester) async {
    await tester.pumpWidget(_bangunAplikasi());
    await tester.pump();

    final chip = find.widgetWithText(ChoiceChip, 'Tafsir');
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump();

    final tafsir =
        daftarKajianVideo.where((video) => video.category == 'Tafsir').toList();
    expect(tafsir, isNotEmpty);
    for (final video in tafsir) {
      expect(find.text(video.judulTampil), findsOneWidget);
    }
    final bukanTafsir =
        daftarKajianVideo.firstWhere((video) => video.category != 'Tafsir');
    expect(find.text(bukanTafsir.judulTampil), findsNothing);
  });

  test('kajian terdaftar sebagai fitur yang bisa dicari', () {
    expect(
      AppFeatures.judulUntukRute('/kajian', fallback: 'Lewat'),
      'Kajian',
    );
    expect(
      AppFeatures.search('ceramah').map((feature) => feature.route),
      contains('/kajian'),
    );
  });
}
