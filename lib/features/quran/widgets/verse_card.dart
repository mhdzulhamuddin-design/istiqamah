import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/quran_data.dart';
import '../../../core/settings_provider.dart';

/// Satu kartu ayat di halaman baca.
///
/// Dipisah dari [ReaderPage] supaya perubahan tampilan ayat tidak perlu
/// menyentuh logika gulir, audio, dan penyimpanan progres di halaman itu.
class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.verse,
    required this.highlighted,
    required this.active,
    required this.sounding,
    required this.bookmarked,
    required this.arabicSize,
    required this.translationSize,
    required this.showTranslation,
    required this.showTransliteration,
    required this.onBookmark,
    required this.onPlay,
    required this.onCopy,
    this.catatan,
    this.onCatatan,
  });

  final VerseInfo verse;

  /// Ayat yang sedang dituju (dari tautan) atau sedang diputar.
  final bool highlighted;

  /// Ayat ini adalah ayat aktif pemutar, terlepas dari sedang diputar atau
  /// dijeda.
  final bool active;

  /// Ayat ini benar-benar sedang berbunyi.
  final bool sounding;

  final bool bookmarked;
  final double arabicSize;
  final double translationSize;
  final bool showTranslation;
  final bool showTransliteration;
  final VoidCallback onBookmark;
  final VoidCallback onPlay;
  final VoidCallback onCopy;

  /// Isi catatan pribadi pengguna pada ayat ini, kalau ada.
  final String? catatan;

  /// Dikirim only bila halaman pembaca mengaktifkan fitur catatan.
  final VoidCallback? onCatatan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark
        ? Color.lerp(AppColors.primary, Colors.white, 0.5)!
        : AppColors.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: highlighted ? null : scheme.surface,
        gradient: highlighted
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: isDark ? 0.18 : 0.10),
                  AppColors.gold.withValues(alpha: isDark ? 0.07 : 0.035),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: highlighted
              ? accent.withValues(alpha: 0.55)
              : scheme.outlineVariant.withValues(alpha: 0.45),
          width: highlighted ? 1.5 : 1,
        ),
        boxShadow: isDark ? null : AppShadow.kartu(AppColors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _VerseNumber(
                  number: verse.number,
                  sounding: sounding,
                  accent: accent,
                ),
                const SizedBox(width: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: active
                      ? _PlayingBadge(
                          key: const ValueKey('playing'),
                          accent: accent,
                        )
                      : const SizedBox.shrink(key: ValueKey('idle')),
                ),
                const Spacer(),
                if (onCatatan != null) ...[
                  _VerseAction(
                    icon: (catatan ?? '').trim().isEmpty
                        ? Icons.note_alt_outlined
                        : Icons.note_alt_rounded,
                    tooltip: (catatan ?? '').trim().isEmpty
                        ? 'Tulis catatan'
                        : 'Lihat catatan',
                    color: (catatan ?? '').trim().isEmpty
                        ? mutedTextColor(context)
                        : accent,
                    onPressed: onCatatan!,
                  ),
                  const SizedBox(width: 2),
                ],
                _VerseAction(
                  icon: bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  tooltip: bookmarked ? 'Hapus tanda' : 'Tandai ayat',
                  color: bookmarked ? accent : mutedTextColor(context),
                  onPressed: onBookmark,
                ),
                const SizedBox(width: 2),
                _VerseAction(
                  icon: sounding
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_fill_rounded,
                  tooltip: sounding ? 'Berhenti' : 'Putar ayat',
                  color: accent,
                  size: 26,
                  onPressed: onPlay,
                ),
                const SizedBox(width: 2),
                _VerseAction(
                  icon: Icons.copy_rounded,
                  tooltip: 'Salin ayat',
                  color: mutedTextColor(context),
                  onPressed: onCopy,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: verse.arabic),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: _AyahEndMark(number: verse.number, accent: accent),
                  ),
                ],
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: arabicSize,
                height: 2.05,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
                fontFamilyFallback: kFontCadanganArab,
              ),
            ),
            if (showTransliteration &&
                verse.transliteration.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                verse.transliteration,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: (translationSize - 2).clamp(
                    SettingsProvider.translationFontMin,
                    SettingsProvider.translationFontMax,
                  ),
                  height: 1.5,
                  color: mutedTextColor(context),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (showTranslation) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.07 : 0.045),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.14 : 0.10),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          size: 12,
                          color: accent.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'TERJEMAHAN',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: accent.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      verse.translation,
                      style: TextStyle(
                        fontSize: translationSize,
                        height: 1.65,
                        color: bodyTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if ((catatan ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: isDark ? 0.10 : 0.06),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit_note_rounded,
                            size: 12, color: AppColors.goldTua),
                        const SizedBox(width: 5),
                        Text(
                          'CATATAN SAYA',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                            color: AppColors.goldTua,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      catatan!.trim(),
                      style: TextStyle(
                        fontSize: translationSize,
                        height: 1.5,
                        color: bodyTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VerseNumber extends StatelessWidget {
  const _VerseNumber({
    required this.number,
    required this.sounding,
    required this.accent,
  });

  final int number;
  final bool sounding;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: sounding ? accent : accent.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: sounding ? accent : accent.withValues(alpha: 0.18),
        ),
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: sounding ? Colors.white : accent,
          ),
        ),
      ),
    );
  }
}

class _PlayingBadge extends StatelessWidget {
  const _PlayingBadge({super.key, required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.graphic_eq_rounded, size: 13, color: accent),
          const SizedBox(width: 5),
          Text(
            'MEMUTAR',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _AyahEndMark extends StatelessWidget {
  const _AyahEndMark({required this.number, required this.accent});

  final int number;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 9.5,
            height: 1,
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
      ),
    );
  }
}

class _VerseAction extends StatelessWidget {
  const _VerseAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
    this.size = 20,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: size, color: color),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    );
  }
}
