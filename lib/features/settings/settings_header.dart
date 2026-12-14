import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/settings_provider.dart';
import '../../shared/widgets/foto_profil.dart';
import '../home/ornamen_masjid.dart';
import 'foto_profil_service.dart';

/// Header Pengaturan: gradien emerald dan ornamen masjid, tanpa pencarian,
/// notifikasi, sapaan, maupun tanggal — supaya halaman tetap fokus.
class SettingsHeader extends ConsumerWidget {
  const SettingsHeader({super.key});

  static const double tinggiKonten = 140;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = SettingsProvider();
    final topInset = MediaQuery.paddingOf(context).top;
    final user = ref.watch(profilUserProvider).valueOrNull;
    final uid = user?.uid;
    if (uid != null) unawaited(FotoProfilService.muat(uid));
    final nama = user?.displayName?.trim();

    return ValueListenableBuilder<String>(
      valueListenable: settings.headerTheme,
      builder: (context, _, __) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: SizedBox(
          height: topInset + tinggiKonten,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: settings.headerGradient),
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(30)),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: OrnamenMasjid(
                      opacity: 0.10,
                      color: Colors.white,
                      emas: AppColors.goldLight,
                    ),
                  ),
                  Positioned(
                    top: -70,
                    right: -44,
                    width: 190,
                    height: 190,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.035),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, topInset + 22, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            strings(context).pengaturan,
                            style: const TextStyle(
                              fontSize: 30,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        _avatar(context, uid, user?.photoURL, nama),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar(
    BuildContext context,
    String? uid,
    String? fotoUrl,
    String? nama,
  ) {
    final inisial =
        (nama ?? '').isEmpty ? null : nama!.characters.first.toUpperCase();
    final fallback = ColoredBox(
      color: Colors.white.withValues(alpha: 0.16),
      child: Center(
        child: inisial == null
            ? const Icon(Icons.person_outline_rounded,
                size: 20, color: AppColors.goldLight)
            : Text(
                inisial,
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );

    return GestureDetector(
      onTap: () => context.push('/edit-profil'),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.68),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ValueListenableBuilder<int>(
          valueListenable: FotoProfilService.versi,
          builder: (context, _, __) => FotoProfil(
            path: uid == null ? null : FotoProfilService.pathUntuk(uid),
            url: fotoUrl,
            fallback: fallback,
          ),
        ),
      ),
    );
  }
}
