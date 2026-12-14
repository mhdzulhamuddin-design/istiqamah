import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../shared/widgets/modern_card.dart';
import 'check_in_service.dart';
import 'star_service.dart';

/// Kartu check-in harian. Statusnya sama dengan penanda di kalender Hijriah.
///
/// Check-in hanya bisa dilakukan pengguna yang sudah masuk, dan setiap
/// check-in memberi 10 bintang.
class CheckInCard extends ConsumerWidget {
  const CheckInCard({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hari = now ?? DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    final sudahMasuk = ref.watch(profilUserProvider).valueOrNull != null;

    return ValueListenableBuilder<int>(
      valueListenable: CheckInService.instance.versi,
      builder: (context, _, __) {
        final sudah = CheckInService.instance.sudah(hari);
        final streak = CheckInService.instance.streak(now: hari);

        return ValueListenableBuilder<int>(
          valueListenable: StarService.instance.total,
          builder: (context, bintang, __) => ModernCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    sudah
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline,
                    color: accentColorOnSurface(context),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        sudah ? 'Sudah check-in hari ini' : 'Check-in hari ini',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        !sudahMasuk
                            ? 'Masuk dulu untuk check-in'
                            : streak > 0
                                ? 'Streak $streak hari berturut-turut'
                                : 'Mulai streak ibadahmu hari ini',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: mutedTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded,
                              size: 13, color: AppColors.goldTua),
                          const SizedBox(width: 3),
                          Text(
                            '$bintang bintang',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldTua,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  // Setelah check-in tidak ada tombol batal: cukup ditandai.
                  onPressed: !sudahMasuk
                      ? () => context.push('/login')
                      : sudah
                          ? null
                          : () async {
                              final ditambah =
                                  await CheckInService.instance.toggle(hari);
                              if (ditambah) {
                                await StarService.instance.tambah();
                              }
                            },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(92, 40),
                    backgroundColor: sudah
                        ? scheme.surfaceContainerHighest
                        : AppColors.primary,
                    foregroundColor: sudah ? scheme.onSurface : Colors.white,
                  ),
                  child: Text(
                    !sudahMasuk
                        ? 'Masuk'
                        : sudah
                            ? 'Sudah Check In'
                            : 'Check In',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
