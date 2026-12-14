import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/auth/validasi_sandi.dart';

/// Batang kekuatan sandi + daftar aturan yang masih belum terpenuhi.
class IndikatorSandi extends StatelessWidget {
  const IndikatorSandi({super.key, required this.sandi});

  final String sandi;

  @override
  Widget build(BuildContext context) {
    final skor = skorSandi(sandi);
    final warna = _warna(skor);
    final muted = mutedTextColor(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for (var i = 1; i <= aturanSandiKuat.length; i++)
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(
                            right: i == aturanSandiKuat.length ? 0 : 4,
                          ),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= skor
                                ? warna
                                : Theme.of(context)
                                    .colorScheme
                                    .outlineVariant
                                    .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                labelKekuatanSandi(skor),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: warna,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final aturan in aturanSandiKuat)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      aturan.cocok(sandi)
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 13,
                      color: aturan.cocok(sandi) ? warna : muted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      aturan.label,
                      style: TextStyle(fontSize: 10.5, color: muted),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Color _warna(int skor) => switch (skor) {
        0 => AppColors.goldTua,
        1 => const Color(0xFFE53935),
        2 => const Color(0xFFF57C00),
        3 => const Color(0xFFF9A825),
        4 => const Color(0xFF43A047),
        _ => AppColors.primary,
      };
}
