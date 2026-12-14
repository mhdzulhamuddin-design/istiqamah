import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/auth/fitur_terkunci.dart';
import '../../core/quran_repository.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_header.dart';
import '../ads/banner_iklan.dart';
import '../quran/data/bookmark_service.dart';
import '../quran/juz_data.dart';

class BookmarkPage extends ConsumerStatefulWidget {
  const BookmarkPage({super.key});

  @override
  ConsumerState<BookmarkPage> createState() => _BookmarkPageState();
}

class _BookmarkPageState extends ConsumerState<BookmarkPage> {
  List<String> items = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      // Dari database, bukan SharedPreferences. Lihat [BookmarkService].
      final semua = await BookmarkService.instance.semuaKunci();
      if (!mounted) return;
      final terurut = semua.toList();
      terurut.sort(_bandingkanKunci);
      setState(() {
        items = terurut;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _memuat = false);
    }
  }

  /// Mengurutkan kunci "surahId:ayat" secara angka, bukan leksikografis.
  ///
  /// Tanpa ini "10:2" akan muncul sebelum "2:255", karena perbandingan string
  /// membandingkan angka, bukan teks.
  static int _bandingkanKunci(String a, String b) {
    final ka = BookmarkService.urai(a);
    final kb = BookmarkService.urai(b);
    if (ka == null || kb == null) return a.compareTo(b);
    if (ka.surahId != kb.surahId) return ka.surahId.compareTo(kb.surahId);
    return ka.verseNumber.compareTo(kb.verseNumber);
  }

  /// Menghapus semua bookmark.
  ///
  /// Penulisan data ditahan sampai pengguna masuk lewat [Writer]. Daftar di
  /// bawah tetap bisa dibaca tanpa akun; hanya aksi menghapus yang butuh.
  Future<void> _clear() async {
    final jalan = await Writer(ref).jalankan(
      context,
      () => BookmarkService.instance.gantiSemuaDariKunci(const []),
      fitur: 'bookmark',
    );
    if (!mounted || !jalan) return;
    setState(() => items = []);
  }

  /// Menghapus satu ayat dari daftar simpanan.
  Future<void> _remove(String kunci) async {
    final data = BookmarkService.urai(kunci);
    if (data == null) return;

    final jalan = await Writer(ref).jalankan(
      context,
      () => BookmarkService.instance.hapus(
        data.surahId,
        data.verseNumber,
      ),
      fitur: 'bookmark',
    );
    if (!mounted || !jalan) return;
    setState(() => items = items.where((item) => item != kunci).toList());
  }

  @override
  Widget build(BuildContext c) {
    final surahIds = <int>{};
    final juzIds = <int>{};
    for (final kunci in items) {
      final data = BookmarkService.urai(kunci);
      if (data == null) continue;
      surahIds.add(data.surahId);
      final juz = JuzData.juzOf(data.surahId, data.verseNumber);
      if (juz != null) juzIds.add(juz);
    }

    return Scaffold(
      body: Column(
        children: [
          AppPageHeader(
            eyebrow: 'AL-QUR\'AN',
            title: 'Bookmark',
            subtitle: Text(
              items.isEmpty
                  ? 'Simpan ayat untuk dibaca kembali nanti'
                  : '${items.length} ayat tersimpan',
            ),
            icon: Icons.bookmark_rounded,
            actions: [
              if (items.isNotEmpty)
                _GlassAction(
                  icon: Icons.delete_sweep_outlined,
                  tooltip: 'Hapus semua',
                  onPressed: _clear,
                ),
            ],
            bottom: _BookmarkSummary(
              ayat: items.length,
              surah: surahIds.length,
              juz: juzIds.length,
              memuat: _memuat,
            ),
          ),
          // Banner hanya muncul kalau belum masuk. Setelah masuk, baris ini
          // hilang dan daftar naik ke atas tanpa tersisa ruang kosong.
          if (ref.watch(authStateProvider).valueOrNull == null)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: BannerButuhAkun(namaFitur: 'Bookmark'),
            ),
          Expanded(child: _buildBody(c)),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }

  Widget _buildBody(BuildContext c) {
    if (_memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    return items.isEmpty ? _buildEmpty() : _buildList(c);
  }

  Widget _buildEmpty() => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.18),
                      AppColors.primary.withValues(alpha: 0.04),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.16),
                  ),
                ),
                child: Icon(
                  Icons.bookmark_add_outlined,
                  size: 40,
                  color: accentColorOnSurface(context),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Belum ada bookmark',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Simpan ayat favoritmu dengan menekan ikon bookmark saat '
                'membaca, lalu temukan kembali di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: mutedTextColor(context),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: () => context.push('/quran'),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Jelajahi Al-Qur\'an'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildList(BuildContext c) => RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            AppSpacing.bottomContent,
          ),
          // +1 untuk banner di akhir daftar.
          itemCount: items.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (c, i) {
            if (i == items.length) {
              return const Padding(
                padding: EdgeInsets.only(top: 8),
                child: BannerIklan(),
              );
            }
            return _BookmarkCard(
              kunci: items[i],
              onRemove: () => _remove(items[i]),
            );
          },
        ),
      );
}

/// Panel kaca ringkas di bawah judul header.
class _BookmarkSummary extends StatelessWidget {
  const _BookmarkSummary({
    required this.ayat,
    required this.surah,
    required this.juz,
    required this.memuat,
  });

  final int ayat;
  final int surah;
  final int juz;
  final bool memuat;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.10)
            : AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.primary.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              value: memuat ? '—' : '$ayat',
              label: 'Ayat',
            ),
          ),
          const _SummaryDivider(),
          Expanded(
            child: _SummaryItem(
              value: memuat ? '—' : '$surah',
              label: 'Surah',
            ),
          ),
          const _SummaryDivider(),
          Expanded(
            child: _SummaryItem(
              value: memuat ? '—' : '$juz',
              label: 'Juz',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOnSurface(context);
    final muted = mutedTextColor(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: accent,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: muted,
          ),
        ),
      ],
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1,
      height: 24,
      color: isDark
          ? Colors.white.withValues(alpha: 0.16)
          : AppColors.primary.withValues(alpha: 0.14),
    );
  }
}

/// Tombol aksi bulat bergaya kaca di header.
class _GlassAction extends StatelessWidget {
  const _GlassAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark
          ? Colors.white.withValues(alpha: 0.14)
          : AppColors.primary.withValues(alpha: 0.08),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white : AppColors.primary,
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// Kartu satu ayat yang tersimpan.
class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({required this.kunci, required this.onRemove});

  final String kunci;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final data = BookmarkService.urai(kunci);
    if (data == null) return const SizedBox.shrink();

    final surah = QuranRepository.surah(data.surahId);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = accentColorOnSurface(context);
    final gold = isDark ? AppColors.gold : AppColors.goldTua;
    final juz = JuzData.juzOf(data.surahId, data.verseNumber);
    final radius = BorderRadius.circular(AppRadius.xl);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark ? null : AppShadow.kartu(AppColors.primary),
      ),
      child: Material(
        color: scheme.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(
            '/quran/${data.surahId}?ayah=${data.verseNumber}',
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                _SurahNumber(number: data.surahId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              surah?.latin ?? 'Surah #${data.surahId}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.15,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          if (surah != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              surah.arabic,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 20,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: gold,
                                fontFamilyFallback: kFontCadanganArab,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Text(
                              'Ayat ${data.verseNumber}',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                          if (juz != null) ...[
                            const SizedBox(width: 7),
                            Text(
                              'Juz $juz',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: mutedTextColor(context),
                              ),
                            ),
                          ],
                          if (surah != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              '•',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: mutedTextColor(context),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                surah.meaning,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: mutedTextColor(context),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Hapus bookmark',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.bookmark_remove_outlined,
                    size: 19,
                    color: mutedTextColor(context),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge nomor surah dengan gradien tipis.
class _SurahNumber extends StatelessWidget {
  const _SurahNumber({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final accent = accentColorOnSurface(context);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.22),
            accent.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Center(
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
      ),
    );
  }
}
