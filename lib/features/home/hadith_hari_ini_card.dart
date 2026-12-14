import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../core/hadith_repository.dart';
import '../../shared/widgets/modern_card.dart';

/// Kartu "Hadits Hari Ini" di Beranda.
///
/// Isinya satu hadits pilihan yang berganti mengikuti tanggal, lengkap dengan
/// teks Arab, terjemahan, dan sumbernya. Bisa disalin ke papan klip supaya
/// mudah dibagikan.
class HadithHariIniCard extends StatelessWidget {
  const HadithHariIniCard({super.key, this.now});

  /// Dipakai pratinjau/golden supaya hadits harian deterministik.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = mutedTextColor(context);
    final gold = Theme.of(context).brightness == Brightness.dark
        ? AppColors.goldLight
        : AppColors.goldTua;
    final hadith = HadithRepository.untukTanggal(now ?? DateTime.now());

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.24),
                  ),
                ),
                child: Icon(
                  Icons.format_quote_rounded,
                  size: 20,
                  color: gold,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Hadits Hari Ini',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: gold,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      hadith.source,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.2,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Salin hadits',
                visualDensity: VisualDensity.compact,
                constraints:
                    const BoxConstraints.tightFor(width: 36, height: 36),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.gold.withValues(alpha: 0.12),
                  side: BorderSide(
                    color: AppColors.gold.withValues(alpha: 0.18),
                  ),
                ),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text:
                          '${hadith.arabic}\n\n"${hadith.text}"\n— ${hadith.source}',
                    ),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Hadits hari ini disalin')),
                  );
                },
                icon: Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.12),
              ),
            ),
            child: Text(
              hadith.arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontSize: 22,
                height: 1.7,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
                fontFamilyFallback: kFontCadanganArab,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hadith.text,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
