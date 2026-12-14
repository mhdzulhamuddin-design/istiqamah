import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/quran_logo.dart';

/// Kerangka halaman autentikasi: logo, judul, dan area isian.
///
/// Dipakai bersama oleh halaman masuk dan daftar supaya keduanya punya
/// jarak, warna, dan sudut yang sama. Tanpa ini dua halaman yang seharusnya
/// terasa seperti satu akan berubah sendiri-sendiri.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.judul,
    required this.subjudul,
    required this.children,
  });

  final String judul;
  final String subjudul;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              // Lebar dibatasi supaya isian tidak melebar di layar tablet
              // sampai tidak terbaca lagi.
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: QuranLogo(size: 64)),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    judul,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subjudul,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: mutedTextColor(context),
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
