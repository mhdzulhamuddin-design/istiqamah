import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../../core/app_features.dart';
import '../../../../shared/widgets/modern_card.dart';

/// Kartu khusus untuk membuka buku PDF "Tuntunan Shalat".
///
/// Sengaja tidak masuk grid akses cepat supaya buku ini punya ruang sendiri
/// dan tidak bersaing dengan delapan ikon lingkaran di Beranda.
class TuntunanShalatCard extends StatelessWidget {
  const TuntunanShalatCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emas = isDark ? AppColors.goldLight : AppColors.goldTua;
    final skema = Theme.of(context).colorScheme;

    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(13, 13, 10, 13),
      child: InkWell(
        onTap: () => context.push('/tuntunan-shalat'),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: isDark ? 0.18 : 0.10),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: isDark ? 0.45 : 0.28),
                ),
              ),
              child: Image.asset(
                AppIconAssets.tuntunanShalat,
                width: 38,
                height: 38,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tuntunan Shalat',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: skema.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Buku panduan shalat lengkap dalam bentuk PDF',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.3,
                      color: mutedTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book_rounded, size: 13, color: emas),
                      const SizedBox(width: 4),
                      Text(
                        'Baca buku',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: emas,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 22),
          ],
        ),
      ),
    );
  }
}
