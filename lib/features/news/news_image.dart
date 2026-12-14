import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Gambar berita dengan placeholder saat dimuat atau gagal.
///
/// Sengaja dipisah supaya bisa dipakai bersama oleh halaman Kabar Islam dan
/// kartu berita ringkas di Beranda.
class BeritaImage extends StatelessWidget {
  const BeritaImage({
    super.key,
    required this.imageUrl,
  });

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const _BeritaImagePlaceholder();
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _BeritaImagePlaceholder();
      },
      errorBuilder: (_, __, ___) => const _BeritaImagePlaceholder(),
    );
  }
}

class _BeritaImagePlaceholder extends StatelessWidget {
  const _BeritaImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color.alphaBlend(
              AppColors.primary.withValues(alpha: 0.65),
              AppColors.primaryDark,
            ),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.newspaper_rounded,
          size: 42,
          color: Colors.white.withValues(alpha: 0.20),
        ),
      ),
    );
  }
}
