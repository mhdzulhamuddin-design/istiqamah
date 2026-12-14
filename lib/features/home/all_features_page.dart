import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/app_features.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/circle_feature_tile.dart';
import '../../shared/widgets/modern_card.dart';
import '../ads/banner_iklan.dart';

/// Halaman "Lihat Semua": menampilkan seluruh fitur aplikasi, dikelompokkan
/// per kategori.
///
/// Daftar ini dibangun dari [AppFeatures.all] yang juga menjadi sumber data
/// pencarian global, jadi setiap fitur yang ada di sini pasti bisa dicari
/// juga lewat kotak pencarian di beranda.
class AllFeaturesPage extends StatefulWidget {
  const AllFeaturesPage({super.key});

  @override
  State<AllFeaturesPage> createState() => _AllFeaturesPageState();
}

class _AllFeaturesPageState extends State<AllFeaturesPage> {
  /// Filter kategori yang sedang aktif. Kosong = semua ditampilkan.
  FeatureGroup? _filter;

  @override
  Widget build(BuildContext context) {
    final groups = _filter == null ? AppFeatures.activeGroups : [_filter!];

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.grid_view_rounded,
            eyebrow: strings(context).ringkasanFitur(
              AppFeatures.tampil.length,
              AppFeatures.activeGroups.length,
            ),
            title: strings(context).semuaFitur,
            subtitle: Text(strings(context).semuaFiturSub),
          ),
          _buildFilterBar(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                AppSpacing.bottomContentWithSafeArea(context),
              ),
              children: [
                for (final group in groups) ...[
                  _buildGroupHeader(group),
                  const SizedBox(height: 10),
                  ModernCard(
                    radius: 22,
                    padding: const EdgeInsets.fromLTRB(10, 14, 10, 4),
                    child: CircleFeatureGrid(
                      itemCount: AppFeatures.inGroup(group).length,
                      itemBuilder: (context, i) {
                        final feature = AppFeatures.inGroup(group)[i];
                        return CircleFeatureTile(
                          icon: feature.icon,
                          iconAsset: feature.iconAsset,
                          label: strings(context).terjemah(feature.title),
                          // Keterangan tidak muat di dalam lingkaran, jadi
                          // muncul saat label ditekan lama.
                          tooltip: strings(context).terjemah(feature.subtitle),
                          onTap: () => context.push(feature.route),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                // Iklan di akhir daftar, setelah semua kategori. Bukan di
                // antara kategori, karena itu memotong kelompok dan
                // membuat daftar terasa berantakan.
                const BannerIklan(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Baris filter kategori (pil), bisa digeser horizontal.
  Widget _buildFilterBar() => SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            _filterPill(
              null,
              strings(context).terjemah('Semua'),
              Icons.apps_rounded,
              AppIconAssets.semua,
            ),
            for (final group in AppFeatures.activeGroups)
              _filterPill(
                group,
                strings(context).terjemah(group.label),
                group.icon,
                group.iconAsset,
              ),
          ],
        ),
      );

  Widget _filterPill(
    FeatureGroup? group,
    String label,
    IconData icon, [
    String? asset,
  ]) {
    final selected = _filter == group;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final primary = accentColorOnSurface(context);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected
            ? AppColors.primary
            : isDark
                ? scheme.surfaceContainerHighest.withValues(alpha: 0.55)
                : scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _filter = group),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                appFeatureIcon(
                  icon,
                  size: 26,
                  color: selected ? Colors.white : primary,
                  asset: asset,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupHeader(FeatureGroup group) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    final count = AppFeatures.inGroup(group).length;

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.09),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.12),
            ),
          ),
          child: appFeatureIcon(
            group.icon,
            size: 34,
            color: primary,
            asset: group.iconAsset,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            strings(context).terjemah(group.label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.07),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            '$count fitur',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: primary,
            ),
          ),
        ),
      ],
    );
  }
}
