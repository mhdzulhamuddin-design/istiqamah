import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/app_features.dart';
import 'package:quranku/shared/widgets/circle_feature_tile.dart';

/// Lebar layar yang dipakai sebagai patokan: 384 dp, yaitu 1080 px pada
/// density 2.8125 (perangkat Samsung kelas atas). Ini salah satu lebar
/// paling umum untuk perangkat yang jadi target aplikasi.
const double _lebarLayar = 384;

void main() {
  // Semua nama fitur yang tampil sebagai label di bawah ikon. Diambil
  // langsung dari registry supaya tes ini ikut gagal kalau ada fitur baru
  // dengan nama yang lebih panjang dari yang dipastikan muat di sini.
  final semuaLabel = AppFeatures.all.map((f) => f.title).toList();

  // Label terpanjang saat ini, dipakai sebagai kasus terburuk.
  final labelTerpanjang = semuaLabel.reduce(
    (a, b) => a.length >= b.length ? a : b,
  );

  /// Membangun grid selebar [lebar] dp dengan padding 16 dp kiri dan kanan,
  /// sama seperti [AllFeaturesPage].
  ///
  /// Lebar dibatasi lewat [SizedBox], bukan lewat MediaQuery: grid tetap
  /// memakai lebar piksel dari tampilan tes, jadi(MediaQuery) tidak
  /// mempersempit sel sama sekali.
  Widget bungkus({
    required int jumlah,
    required String Function(int) label,
    double lebar = _lebarLayar,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: lebar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CircleFeatureGrid(
                itemCount: jumlah,
                itemBuilder: (context, i) => CircleFeatureTile(
                  icon: Icons.star_rounded,
                  label: label(i),
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('label terpanjang boleh dua baris', (tester) async {
    await tester.pumpWidget(
      bungkus(jumlah: 1, label: (_) => labelTerpanjang),
    );
    await tester.pumpAndSettle();

    final teks = tester.widget<Text>(find.text(labelTerpanjang));
    expect(
      teks.maxLines,
      CircleFeatureTile.labelMaxLines,
      reason: 'label harus boleh dua baris; satu baris plus ellipsis '
          'artinya nama fitur jadi tidak terbaca',
    );
    expect(teks.maxLines, 2);
  });

  testWidgets('isi tile tidak lebih tinggi dari cellExtent', (tester) async {
    await tester.pumpWidget(
      bungkus(jumlah: 1, label: (_) => labelTerpanjang),
    );
    await tester.pumpAndSettle();

    // Kalau isi tile lebih tinggi daripada tinggi sel grid, Flutter
    // complained overflow tapi tidak menggagalkan tes secara otomatis.
    // Diperiksa langsung supaya regresi ini ketahuan.
    final tinggi = tester
        .getSize(
          find
              .descendant(
                of: find.byType(CircleFeatureTile),
                matching: find.byType(Column),
              )
              .first,
        )
        .height;

    expect(
      tinggi,
      lessThanOrEqualTo(CircleFeatureTile.cellExtent),
      reason: 'isi tile $tinggi lebih dari cellExtent '
          '${CircleFeatureTile.cellExtent}, teks akan terpotong grid',
    );
  });

  testWidgets('seluruh nama fitur tampil tanpa overflow', (tester) async {
    await tester.pumpWidget(
      bungkus(jumlah: semuaLabel.length, label: (i) => semuaLabel[i]),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in semuaLabel) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('label terbaca di layar sempit 320 dp', (tester) async {
    await tester.pumpWidget(
      bungkus(
          jumlah: semuaLabel.length, label: (i) => semuaLabel[i], lebar: 320),
    );
    await tester.pumpAndSettle();

    expect(
      tester.takeException(),
      isNull,
      reason: 'grid harus tetap rapi di layar kecil',
    );

    // (320 - 32 padding - 3 * 6 jarak) / 4 kolom = 67.5 dp per sel.
    final lebarSel = tester.getSize(find.byType(CircleFeatureTile).first).width;
    expect(lebarSel, moreOrLessEquals(67.5, epsilon: 0.5));
  });

  test('dua baris cukup untuk semua nama fitur saat ini', () {
    // Dubuh pengaman: kalau suatu saat ada nama fitur yang tidak muat dua
    // baris, tes ini gagal lebih awal dan jelas penyebabnya.
    const lebarPerBaris = 15; // karakter, perkiraan konservatif untuk font 11
    for (final label in semuaLabel) {
      final baris = (label.length / lebarPerBaris).ceil();
      expect(
        baris,
        lessThanOrEqualTo(CircleFeatureTile.labelMaxLines),
        reason: '"$label" butuh $baris baris, melebihi '
            '${CircleFeatureTile.labelMaxLines}',
      );
    }
  });
}
