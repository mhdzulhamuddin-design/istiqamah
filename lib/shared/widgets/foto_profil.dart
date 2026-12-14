import 'dart:io';

import 'package:flutter/material.dart';

/// Avatar yang bisa menampilkan tiga sumber:
///  1. foto lokal hasil Edit Profil ([path]),
///  2. foto dari profil Firebase ([url]),
///  3. [fallback] berupa inisial/ikon.
///
/// Foto lokal didahulukan supaya pilihan pengguna tidak tertimpa foto Google.
class FotoProfil extends StatelessWidget {
  const FotoProfil({
    super.key,
    this.path,
    this.url,
    required this.fallback,
  });

  final String? path;
  final String? url;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final lokal = path?.trim();
    if (lokal != null && lokal.isNotEmpty && File(lokal).existsSync()) {
      return Image.file(
        File(lokal),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    final jaringan = url?.trim();
    if (jaringan != null && jaringan.isNotEmpty) {
      return Image.network(
        jaringan,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return fallback;
  }
}
