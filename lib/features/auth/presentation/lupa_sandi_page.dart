import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/auth/auth_providers.dart';
import 'auth_layout.dart';
import 'login_page.dart';

/// Halaman lupa kata sandi.
///
/// Isinya satu kolom email saja. Kalau email-nya valid, Firebase mengirim tautan
/// reset ke kotak surat itu, dan tautannya membuka halaman web Firebase di
/// mana pengguna memilih kata sandi baru.
///
/// Halaman ini **tidak pernah** memberi tahu apakah sebuah email terdaftar.
/// Kalau pesan "email tidak ditemukan" ditampilkan, halaman ini bisa dipakai
/// untuk memeriksa email mana saja yang punya akun di aplikasi. Karena itu galat
/// memeriksa email mana saja yang punya akun di aplikasi. Karena itu galat
/// "user-not-found" diperlakukan sama seperti berhasil: pesan yang sama
/// ditampilkan untuk semua kasus.
class LupaSandiPage extends ConsumerStatefulWidget {
  const LupaSandiPage({super.key});

  @override
  ConsumerState<LupaSandiPage> createState() => _LupaSandiPageState();
}

class _LupaSandiPageState extends ConsumerState<LupaSandiPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sedangMemproses = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _sedangMemproses = true);
    final email = _email.text.trim();
    try {
      await ref.read(authServiceProvider).kirimTautanResetSandi(email);
    } catch (e) {
      // Kegagalan tidak mengubah apa yang ditampilkan ke pengguna. Lihat
      // catatan di documen kelas.
      if (kDebugMode) {
        debugPrint('Kirim tautan reset sandi gagal: $e');
      }
    }
    if (!mounted) return;
    setState(() => _sedangMemproses = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kalau $email terdaftar, tautan untuk mengganti kata sandi sudah '
          'dikirim ke kotak surat itu.',
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      judul: 'Lupa Kata Sandi',
      subjudul:
          'Masukkan email Anda. Kami akan mengirim tautan untuk mengganti '
          'kata sandi.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autocorrect: false,
                enabled: !_sedangMemproses,
                onFieldSubmitted: (_) => _kirim(),
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: pesanGalatEmail,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _sedangMemproses ? null : _kirim,
                child: _sedangMemproses
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(terjemahTeks('Kirim Tautan')),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: TextButton(
            onPressed:
                _sedangMemproses ? null : () => Navigator.of(context).pop(),
            child: Text(terjemahTeks('Kembali ke halaman masuk')),
          ),
        ),
      ],
    );
  }
}
