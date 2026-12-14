import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/auth/validasi_sandi.dart';
import '../../../shared/widgets/indikator_sandi.dart';
import 'auth_layout.dart';
import 'login_page.dart';

/// Halaman daftar akun.
///
/// Alurnya sengaja sama dengan halaman masuk: email + kata sandi. Tidak ada
/// nama, nomor telepon, atau data lain yang tidak dipakai untuk sinkronisasi,
/// karena setiap data yang dikumpulkan harus dijelaskan di kebijakan privasi
/// dan diisi di formulir Data Safety Play Store.
class DaftarPage extends ConsumerStatefulWidget {
  const DaftarPage({super.key});

  @override
  ConsumerState<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends ConsumerState<DaftarPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _kataSandi = TextEditingController();
  final _ulangiSandi = TextEditingController();
  bool _menyembunyikanSandi = true;
  bool _sedangMemproses = false;

  @override
  void dispose() {
    _email.dispose();
    _kataSandi.dispose();
    _ulangiSandi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _sedangMemproses = true);
    try {
      await ref.read(authServiceProvider).daftar(
            _email.text.trim(),
            _kataSandi.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(terjemahTeks('Akun dibuat. Selamat datang!'))),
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

  Future<void> _daftarDenganGoogle() async {
    setState(() => _sedangMemproses = true);
    try {
      final hasil = await ref.read(authServiceProvider).masukDenganGoogle();
      if (!mounted) return;
      if (hasil == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(terjemahTeks('Daftar dengan Google dibatalkan.'))),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(terjemahTeks('Selamat datang!'))),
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

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      judul: 'Buat Akun',
      subjudul: 'Satu akun untuk semua perangkat Anda.',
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
                validator: pesanGalatEmail,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _kataSandi,
                obscureText: _menyembunyikanSandi,
                textInputAction: TextInputAction.next,
                enabled: !_sedangMemproses,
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
                onChanged: (_) => setState(() {}),
                validator: (nilai) => galatSandiKuat(nilai ?? ''),
              ),
              IndikatorSandi(sandi: _kataSandi.text),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _ulangiSandi,
                obscureText: _menyembunyikanSandi,
                textInputAction: TextInputAction.done,
                enabled: !_sedangMemproses,
                onFieldSubmitted: (_) => _daftar(),
                decoration: const InputDecoration(
                  labelText: 'Ulangi kata sandi',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
                validator: (nilai) {
                  if ((nilai ?? '').isEmpty) return 'Ulangi kata sandi Anda.';
                  if (nilai != _kataSandi.text) {
                    return 'Kata sandi tidak sama.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _sedangMemproses ? null : _daftar,
                child: _sedangMemproses
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(terjemahTeks('Daftar')),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const PemisahAtau(),
        const SizedBox(height: AppSpacing.xl),
        TombolGoogle(
          sedangMemproses: _sedangMemproses,
          onPressed: _daftarDenganGoogle,
          label: 'Daftar dengan Google',
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Sudah punya akun?',
              style: TextStyle(color: mutedTextColor(context)),
            ),
            TextButton(
              onPressed: _sedangMemproses ? null : () => context.pop(),
              child: Text(terjemahTeks('Masuk')),
            ),
          ],
        ),
      ],
    );
  }
}
