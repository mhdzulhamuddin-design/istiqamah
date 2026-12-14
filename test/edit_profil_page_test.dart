import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quranku/app/theme.dart';
import 'package:quranku/core/auth/auth_providers.dart';
import 'package:quranku/core/auth/auth_service.dart';
import 'package:quranku/features/settings/edit_profil_page.dart';

class _AkunEmail extends AuthService {
  @override
  bool get punyaKataSandi => true;
}

/// Halaman Edit Profil menggantikan bottom sheet lama.
///
/// Yang diuji: aturan nama tetap sama, dan halaman benar-benar tampil sebagai
/// halaman penuh (bukan `ModalBottomSheet`).
void main() {
  Widget halaman({bool email = false}) => ProviderScope(
        overrides: email
            ? [authServiceProvider.overrideWithValue(_AkunEmail())]
            : const [],
        child: MaterialApp.router(
          theme: buildLightTheme(AppColors.primary),
          routerConfig: GoRouter(
            initialLocation: '/edit-profil',
            routes: [
              GoRoute(
                path: '/edit-profil',
                builder: (_, __) => const EditProfilPage(),
              ),
              GoRoute(
                path: '/settings',
                builder: (_, __) => const Scaffold(body: SizedBox.shrink()),
              ),
            ],
          ),
        ),
      );

  group('validasi nama', () {
    test('spasi di tepi dibuang dan spasi beruntun dirapikan', () {
      expect(
        bersihkanNamaProfil('  Muhammad   Zulhamuddin  '),
        'Muhammad Zulhamuddin',
      );
    });

    test('kapitalisasi tidak diubah', () {
      expect(bersihkanNamaProfil('ibn al-Khattab'), 'ibn al-Khattab');
    });

    test('spasi saja dianggap kosong', () {
      expect(galatNamaProfil('   '), 'Nama tidak boleh kosong.');
      expect(galatNamaProfil(''), 'Nama tidak boleh kosong.');
    });

    test('nama terlalu panjang ditolak', () {
      final panjang = 'a' * (panjangMaksimalNama + 1);
      expect(
        galatNamaProfil(panjang),
        'Nama maksimal $panjangMaksimalNama karakter.',
      );
    });

    test('nama biasa tidak menghasilkan galat', () {
      expect(galatNamaProfil('Zulhamuddin Uddin'), isNull);
    });
  });

  testWidgets('tampil sebagai halaman penuh dengan aksi foto', (tester) async {
    await tester.pumpWidget(halaman());
    await tester.pumpAndSettle();

    expect(find.byType(EditProfilPage), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Edit Profil'), findsWidgets);
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kamera'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('menu ganti kata sandi tampil untuk akun email', (tester) async {
    await tester.pumpWidget(halaman(email: true));
    await tester.pumpAndSettle();

    // Kartu keamanan berada di bawah hero profil, jadi perlu digulir dulu
    // pada layar tes yang pendek.
    for (var i = 0;
        i < 5 && find.text('Keamanan Akun').evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -400));
      await tester.pump();
    }

    expect(find.text('Keamanan Akun'), findsOneWidget);
    expect(find.text('Ganti Kata Sandi'), findsOneWidget);

    await tester.tap(find.text('Ganti Kata Sandi'));
    await tester.pumpAndSettle();

    expect(find.text('Kata sandi saat ini'), findsOneWidget);
    expect(find.text('Kata sandi baru'), findsOneWidget);
    expect(find.text('Ulangi kata sandi baru'), findsOneWidget);
  });

  testWidgets('nama kosong ditolak saat menekan Simpan', (tester) async {
    await tester.pumpWidget(halaman());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('Nama tidak boleh kosong.'), findsOneWidget);
    expect(find.byType(EditProfilPage), findsOneWidget);
  });
}
