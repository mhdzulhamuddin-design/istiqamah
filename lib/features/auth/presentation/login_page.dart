import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/auth/auth_providers.dart';
import 'auth_layout.dart';

/// Pemeriksa format email, dipakai bersama oleh semua halaman auth.
///
/// Dipindah ke sini supaya halaman masuk, daftar, dan lupa sandi pakai
/// validasi yang sama tanpa impor silang.
String? pesanGalatEmail(String? nilai) {
  final teks = nilai?.trim() ?? '';
  if (teks.isEmpty) return 'Email wajib diisi.';
  if (!teks.contains('@') || !teks.contains('.')) {
    return 'Format email tidak valid.';
  }
  return null;
}

/// Pesan yang bisa dipahami pengguna untuk kode galat Firebase.
///
/// Kode bawaan Firebase ("invalid-credential", "too-many-requests") tidak
/// bisa langsung ditampilkan ke pengguna. Pemetaan ini diterapkan di semua
/// halaman auth, jadi pesan yang sama tidak ditulis dua kali.
String pesanGalatAuth(Object error) {
  final kode = error.toString();
  if (kode.contains('invalid-credential') ||
      kode.contains('wrong-password') ||
      kode.contains('user-not-found')) {
    return 'Email atau kata sandi salah.';
  }
  if (kode.contains('email-already-in-use')) {
    return 'Email ini sudah terdaftar. Coba masuk, atau pakai email lain.';
  }
  if (kode.contains('weak-password')) {
    return 'Kata sandi terlalu lemah. Gunakan minimal 8 karakter, '
        'huruf kapital, huruf kecil, angka, dan simbol.';
  }
  if (kode.contains('invalid-email')) {
    return 'Format email tidak valid.';
  }
  if (kode.contains('too-many-requests')) {
    return 'Terlalu banyak percobaan. Tunggu beberapa saat, lalu coba lagi.';
  }
  if (kode.contains('network-request-failed') || kode.contains('network')) {
    return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
  }
  if (kode.contains('user-disabled')) {
    return 'Akun ini dinonaktifkan.';
  }
  if (kode.contains('google-sign-in-no-id-token') ||
      kode.contains('google-sign-in-not-configured')) {
    return 'Google belum dikonfigurasi di aplikasi ini. Hubungi pengembang.';
  }
  if (kode.contains('DEVELOPER_ERROR') ||
      kode.contains('ApiException') ||
      kode.contains('10:')) {
    // Kode 10 = DEVELOPER_ERROR di Credential Manager: OAuth client untuk
    // Android belum dibuat atau fingerprint yang terdaftar tidak cocok.
    return 'Google belum dikonfigurasi. Hubungi aplikasi ini.';
  }
  if (kode.contains('canceled') || kode.contains('dibatalkan')) {
    return 'Masuk dengan Google dibatalkan.';
  }
  if (kode.contains('UNKNOWN_ERROR') ||
      kode.contains('Unknown error') ||
      kode.contains('unknownError')) {
    return 'Gagal terhubung ke Google. Periksa jaringan Anda, lalu coba lagi.';
  }
  return 'Terjadi kesalahan. Coba lagi.';
}

/// Pemeriksa format email untuk halaman masuk.
///
/// Pakai [pesanGalatEmail] yang sudah didefinisikan di atas supaya konsisten
/// dengan halaman daftar dan lupa sandi.
String? _validasiEmail(String? nilai) => pesanGalatEmail(nilai);

/// Garis "atau" di antara dua cara masuk.
///
/// Panah kecil di kedua ujungnya adalah [$Divider] yang diputar 90 derajat.
/// Menariknya adalah simbol "atau" yang tak ada padanannya di Material, jadi
/// baris biasa tidak bisa menyampaikan hal yang sama.
class PemisahAtau extends StatelessWidget {
  const PemisahAtau({super.key});

  @override
  Widget build(BuildContext context) {
    final warna = mutedTextColor(context);
    return Row(
      children: <Widget>[
        Expanded(child: Divider(color: warna, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('atau', style: TextStyle(color: warna, fontSize: 13)),
        ),
        Expanded(child: Divider(color: warna, height: 1)),
      ],
    );
  }
}

/// Tombol masuk atau daftar dengan akun Google.
///
/// Ikon Google memakai warna resmi (biru, merah, kuning, hijau) yang tidak
/// bisa diambil dari enum Material. Warna itu ditulis satu per satu lewat
/// [_warnaGoogle], yang menggambar ulang lambang Google dengan empat strips
/// berwarna; memakai ikon bawaan Material akan tampak salah karena Material
/// tidak menyediakan ikon Google.
/// Warna resmi lambang Google. Material tidak menyediakan ikon Google, dan
/// ikon dari paket pihak ketiga tidak cocok dengan gaya tombol yang sudah
/// dipakai aplikasi ini.
const _googleBiru = Color(0xFF4285F4);
const _googleMerah = Color(0xFFEA4335);
const _googleKuning = Color(0xFFFBBC05);
const _googleHijau = Color(0xFF34A853);

class TombolGoogle extends StatelessWidget {
  const TombolGoogle({
    super.key,
    required this.sedangMemproses,
    required this.onPressed,
    this.label = 'Masuk dengan Google',
  });

  final bool sedangMemproses;
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: sedangMemproses ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surface,
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: sedangMemproses
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const LambangGoogle(
                    biru: _googleBiru,
                    merah: _googleMerah,
                    kuning: _googleKuning,
                    hijau: _googleHijau,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(label),
                ],
              ),
      ),
    );
  }
}

/// Lambang Google empat warna, digambar dengan CustomPainter.
///
/// Material tidak punya ikon Google, dan ikon dari paket ikon pihak ketiga
/// membuat file grewable yang tidak sesuai gaya tombol yang sudah dipakai
/// aplikasi. Menggambarnya sendiri menghasilkan lambang yang tajam di
/// setiap ukuran dan tidak menambah dependensi.
class LambangGoogle extends StatelessWidget {
  const LambangGoogle({
    super.key,
    required this.biru,
    required this.merah,
    required this.kuning,
    required this.hijau,
  });

  final Color biru;
  final Color merah;
  final Color kuning;
  final Color hijau;

  @override
  Widget build(BuildContext context) => SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(painter: PainterGoogle(biru, merah, kuning, hijau)));
}

class PainterGoogle extends CustomPainter {
  PainterGoogle(this.biru, this.merah, this.kuning, this.hijau);

  final Color biru;
  final Color merah;
  final Color kuning;
  final Color hijau;

  @override
  void paint(Canvas canvas, Size size) {
    // Lambang Google adalah empat quarter-lingkaran yang bertemu di tengah,
    // masing-masing dengan satu ujung membulat. Menggambarnya sebagai quarter
    // lingkaran penuh dengan radius sebesar setengah sisi membuat ujungnya
    // ikut membulat, sehingga lambang terlihat bloated di ukuran kecil.
    final s = size.shortestSide;
    final r = s * 0.5;
    final lebar = s * 0.19;
    final tengah = Offset(s * 0.5, s * 0.5);

    void quarter(Offset pusat, double awal, Color warna) {
      canvas.drawPath(
        Path()
          ..arcTo(
            Rect.fromCircle(center: pusat, radius: r),
            awal,
            math.pi / 2,
            false,
          )
          ..lineTo(tengah.dx, tengah.dy)
          ..close(),
        Paint()
          ..color = warna
          ..style = PaintingStyle.fill,
      );
    }

    // Jari-jari dari tengah ke tepi, dipakai sebagai pemotong keempat quarter.
    void jari(double sudut, Color warna) {
      canvas.drawLine(
        tengah,
        tengah + Offset(math.cos(sudut) * r, math.sin(sudut) * r),
        Paint()
          ..color = warna
          ..strokeWidth = lebar
          ..strokeCap = StrokeCap.round,
      );
    }

    // Empat quarter, diputar 90 derajat satu sama lain. Warnanya ikut
    // diputar supaya urutan merah-kuning-hijau-biru sesuai lambang aslinya.
    const warnaUrut = <Color>[
      _googleMerah,
      _googleKuning,
      _googleHijau,
      _googleBiru
    ];
    for (var i = 0; i < 4; i++) {
      final sudut = -math.pi / 2 + i * math.pi / 2;
      final pusat = tengah + Offset(math.cos(sudut) * r, math.sin(sudut) * r);
      quarter(pusat, sudut, warnaUrut[i]);
    }

    // Ujung setiap quarter dibulatkan dengan satu garis dari pusat ke tepi,
    // memakai warna quarter itu sendiri supaya tidak terlihat sebagai coretan.
    for (var i = 0; i < 4; i++) {
      jari(-math.pi / 2 + i * math.pi / 2, warnaUrut[i]);
    }
  }

  @override
  bool shouldRepaint(PainterGoogle lama) =>
      lama.biru != biru || lama.merah != merah;
}

/// Halaman masuk.
///
/// Setelah berhasil, pengguna diarahkan ke beranda. Penjaga rute yang
/// mengalihkan, bukan halaman ini, supaya pengguna yang sudah masuk tidak
/// bisa kembali ke halaman ini lewat tombol back.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _kataSandi = TextEditingController();
  bool _menyembunyikanSandi = true;
  bool _sedangMemproses = false;

  @override
  void dispose() {
    _email.dispose();
    _kataSandi.dispose();
    super.dispose();
  }

  Future<void> _masukDenganGoogle() async {
    setState(() => _sedangMemproses = true);
    try {
      final hasil = await ref.read(authServiceProvider).masukDenganGoogle();
      if (!mounted) return;
      if (hasil == null) {
        // Pengguna menekan batal di layar pemilih akun Google.
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(terjemahTeks('Masuk dengan Google dibatalkan.'))),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(terjemahTeks('Selamat datang kembali!'))),
      );
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      context.go('/');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesanGalatAuth(e))),
      );
    } finally {
      if (mounted) setState(() => _sedangMemproses = false);
    }
  }

  Future<void> _masuk() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _sedangMemproses = true);
    try {
      await ref.read(authServiceProvider).masuk(
            _email.text.trim(),
            _kataSandi.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(terjemahTeks('Selamat datang kembali!'))),
      );
      // Tunggu sebentar agar snackbar terbaca sebelum pindah halaman.
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      context.go('/');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesanGalatAuth(e))),
      );
    } finally {
      if (mounted) setState(() => _sedangMemproses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      judul: 'Masuk',
      subjudul: 'Sinkronkan bookmark dan riwayat baca Anda.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                enabled: !_sedangMemproses,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: _validasiEmail,
              ),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _sedangMemproses
                      ? null
                      : () => context.push('/lupa-sandi'),
                  child: Text(terjemahTeks('Lupa kata sandi?')),
                ),
              ),
              TextFormField(
                controller: _kataSandi,
                obscureText: _menyembunyikanSandi,
                textInputAction: TextInputAction.done,
                enabled: !_sedangMemproses,
                onFieldSubmitted: (_) => _masuk(),
                decoration: InputDecoration(
                  labelText: 'Kata sandi',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _menyembunyikanSandi
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(
                      () => _menyembunyikanSandi = !_menyembunyikanSandi,
                    ),
                  ),
                ),
                validator: (nilai) =>
                    (nilai ?? '').isEmpty ? 'Kata sandi wajib diisi.' : null,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _sedangMemproses ? null : _masuk,
                child: _sedangMemproses
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(terjemahTeks('Masuk')),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const PemisahAtau(),
        const SizedBox(height: AppSpacing.xl),
        TombolGoogle(
          sedangMemproses: _sedangMemproses,
          onPressed: _masukDenganGoogle,
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Belum punya akun?',
              style: TextStyle(color: mutedTextColor(context)),
            ),
            TextButton(
              onPressed:
                  _sedangMemproses ? null : () => context.push('/daftar'),
              child: Text(terjemahTeks('Daftar')),
            ),
          ],
        ),
      ],
    );
  }
}
