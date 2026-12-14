import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/app_features.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../../shared/widgets/section_title.dart';
import 'app_search.dart';

/// Pencarian global: satu kotak untuk mencari fitur aplikasi, surah, dan doa.
///
/// Sebelum ada halaman ini, pencarian hanya bisa finding surah. Sekarang
/// semua isi aplikasi bisa dijangkau dari satu tempat: ketik "tasbih" untuk
/// fitur, "yasin" untuk surah, atau "rumah" untuk doa.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  String _query = '';

  /// Filter jenis hasil. Null = semua jenis ditampilkan.
  SearchKind? _filter;
  SearchResults? _results;
  List<String> _recent = const [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final list = await RecentSearches.load();
    if (mounted) setState(() => _recent = list);
  }

  /// Pencarian berjalan async (doa dibaca dari penyimpanan), jadi hasilnya
  /// dijaga agar tidak menimpa permintaan yang lebih baru.
  Future<void> _runSearch(String term) async {
    setState(() {
      _query = term;
      _searching = term.trim().isNotEmpty;
    });
    if (term.trim().isEmpty) {
      setState(() => _results = null);
      return;
    }

    final results = await AppSearch.search(term);
    if (!mounted || _query != term) return;
    setState(() {
      _results = results;
      _searching = false;
    });

    // Dicatat sebagai riwayat setelah hasil selesai, supaya daftar recent
    // tidak re-trigger pencarian sendiri.
    await RecentSearches.add(term);
    _loadRecent();
  }

  void _clear() {
    _controller.clear();
    _runSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.search_rounded,
            eyebrow: strings(context).pencarianPage,
            title: strings(context).cari,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _buildSearchField(),
          ),
          if (hasQuery) _buildFilterBar(),
          Expanded(
            child: hasQuery ? _buildResults() : _buildSuggestions(),
          ),
        ],
      ),
    );
  }

  /// Kolom pencarian. `onSubmitted` dipakai agar mobile keyboard punya tombol
  /// "Cari" yang jelas, sementara `onChanged` tetap memberi hasil langsung.
  Widget _buildSearchField() {
    final hasQuery = _query.trim().isNotEmpty;
    final scheme = Theme.of(context).colorScheme;
    final primary = accentColorOnSurface(context);

    return TextField(
      controller: _controller,
      focusNode: _focus,
      autofocus: true,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: strings(context).cariHint,
        hintStyle: TextStyle(color: Theme.of(context).hintColor),
        prefixIcon: Icon(Icons.search_rounded, color: primary),
        suffixIcon: hasQuery
            ? IconButton(
                onPressed: _clear,
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Hapus',
              )
            : null,
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
      ),
      style: const TextStyle(fontSize: 15),
      onChanged: _runSearch,
      onSubmitted: (v) async {
        await RecentSearches.add(v);
        _loadRecent();
      },
    );
  }

  /// Chip filter jenis hasil, hanya muncul ketika sedang mencari.
  Widget _buildFilterBar() {
    final kinds = _results?.byKind.keys.toList() ?? const <SearchKind>[];
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _filterChip(null, 'Semua'),
          for (final kind in SearchKind.values)
            // Sembunyikan chip yang tidak punya hasil supaya tidak menggantung.
            if (kinds.contains(kind)) _filterChip(kind, kind.label),
        ],
      ),
    );
  }

  Widget _filterChip(SearchKind? kind, String label) {
    final selected = _filter == kind;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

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
          onTap: () => setState(() => _filter = kind),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : scheme.outlineVariant.withValues(alpha: 0.55),
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_searching) {
      return const Center(child: CircularProgressIndicator());
    }
    final results = _results;
    if (results == null || results.isEmpty) return _buildNoResult(context);

    final grouped = results.byKind;
    // Batasi ke satu jenis, dengan urutan yang tetap.
    final visible = _filter == null
        ? grouped
        : {_filter!: grouped[_filter!] ?? const <SearchHit>[]};

    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 8, 16, AppSpacing.bottomContentWithSafeArea(context)),
      children: [
        Text(
          '${results.hits.length} hasil untuk "${results.query}"',
          style: TextStyle(
            fontSize: 12,
            color: mutedTextColor(context),
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in visible.entries) ...[
          _groupHeader(entry.key, entry.value.length),
          const SizedBox(height: 8),
          for (final hit in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ResultRow(hit: hit),
            ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _groupHeader(SearchKind kind, int count) {
    final primary = accentColorOnSurface(context);
    return Row(
      children: [
        Container(
          width: 4,
          height: 17,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                primary,
                AppColors.gold.withValues(alpha: 0.75),
              ],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          kind.label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: mutedTextColor(context),
          ),
        ),
      ],
    );
  }

  /// Tampilan saat kolom kosong: riwayat pencarian + saran cepat.
  Widget _buildSuggestions() => ListView(
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, AppSpacing.bottomContentWithSafeArea(context)),
        children: [
          if (_recent.isNotEmpty) ...[
            SectionTitle(
              'Pencarian Terakhir',
              actionLabel: 'Hapus',
              onAction: () async {
                await RecentSearches.clear();
                _loadRecent();
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final term in _recent) _termChip(term),
              ],
            ),
            const SizedBox(height: 24),
          ],
          const SectionTitle('Cari Langsung'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final term in const [
                'tasbih',
                'jadwal solat',
                'kiblat',
                'yasin',
                'ayat kursi',
              ])
                _termChip(term),
            ],
          ),
          const SizedBox(height: 24),
          SectionTitle(
            'Surah Populer',
            actionLabel: 'Semua fitur',
            onAction: () => context.push('/all-features'),
          ),
          const SizedBox(height: 10),
          for (final hit in AppSearch.popularSurahs())
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ResultRow(hit: hit),
            ),
        ],
      );

  Widget _termChip(String term) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
      borderRadius: BorderRadius.circular(AppRadius.full),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _controller.text = term;
          _runSearch(term);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.16),
            ),
          ),
          child: Text(
            term,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoResult(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ModernCard(
            radius: 22,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.search_off_rounded,
                    size: 28,
                    color: accentColorOnSurface(context),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Tidak ditemukan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Coba kata kunci lain, atau telusuri daftar fitur.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: mutedTextColor(context),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.push('/all-features'),
                  icon: Icon(Icons.grid_view_rounded, size: 18),
                  label: Text(terjemahTeks('Lihat semua fitur')),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Baris satu hasil: ikon/jumlah, judul, keterangan, dan Potongan teks Arab.
class _ResultRow extends StatelessWidget {
  final SearchHit hit;

  const _ResultRow({required this.hit});

  @override
  Widget build(BuildContext context) {
    final primary = accentColorOnSurface(context);

    return ModernCard(
      radius: 18,
      padding: const EdgeInsets.all(13),
      onTap: () => context.push(hit.route),
      child: Row(
        // Ikon disejajarkan ke atas: baris doa punya tiga baris teks,
        // sehingga ikon di tengah akan terlihat melayang.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _leading(context, primary),
          const SizedBox(width: 13),
          Expanded(child: _details(context)),
          // Nama Arab surah pendek, jadi masih aman di ujung baris. Lebarnya
          // dikunci supaya tidak pernah merebut ruang dari Expanded.
          if (hit.kind == SearchKind.surah && hit.rtlText != null) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 84),
              child: Text(
                hit.rtlText!,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontFamilyFallback: kFontCadanganArab,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Isi teks baris hasil, berbeda tata letak per jenis.
  ///
  /// Doa perlu perlakuan khusus: teks Arab-nya adalah isi doa **seutuhnya**
  /// dan bisa sangat panjang. Kalau dititipkan di ujung [Row] sebagai anak
  /// non-flex, Flutter menghitung lebarnya tanpa batas sehingga [Expanded]
  /// hanya dapat ruang kosong dan baris meluber keluar layar. Karena itu
  /// untuk doa teks Arab ditampilkan sebagai baris tersendiri.
  Widget _details(BuildContext context) {
    final muted = mutedTextColor(context);
    final title = Text(
      hit.kind == SearchKind.feature
          ? strings(context).terjemah(hit.title)
          : hit.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
    );
    final subtitle = Text(
      hit.kind == SearchKind.feature
          ? strings(context).terjemah(hit.subtitle)
          : hit.subtitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 12, height: 1.3, color: muted),
    );

    if (hit.kind == SearchKind.doa) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          title,
          if (hit.rtlText != null) ...[
            const SizedBox(height: 4),
            // Dibatasi 2 baris supaya kartu tidak terlalu tinggi.
            Text(
              hit.rtlText!,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.7,
                fontFamilyFallback: kFontCadanganArab,
              ),
            ),
          ],
          const SizedBox(height: 4),
          subtitle,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        const SizedBox(height: 2),
        subtitle,
      ],
    );
  }

  /// Pemimpin baris: ikon untuk fitur, nomor surah untuk surah, dan
  /// aksen warna untuk doa.
  Widget _leading(BuildContext context, Color primary) {
    switch (hit.kind) {
      case SearchKind.feature:
        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primary.withValues(alpha: 0.16),
                primary.withValues(alpha: 0.07)
              ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: appFeatureIcon(
            hit.icon ?? Icons.apps_rounded,
            color: primary,
            size: 44,
            asset: hit.iconAsset,
          ),
        );
      case SearchKind.surah:
        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          alignment: Alignment.center,
          child: Text(
            hit.badge ?? '',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: primary,
              fontSize: 14,
            ),
          ),
        );
      case SearchKind.doa:
        final gold = Theme.of(context).brightness == Brightness.dark
            ? AppColors.goldLight
            : AppColors.goldTua;
        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.gold.withValues(alpha: 0.24),
                AppColors.gold.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          alignment: Alignment.center,
          child: appFeatureIcon(
            AppFeatures.doaIcon,
            color: gold,
            size: 44,
            asset: AppIconAssets.doa,
          ),
        );
    }
  }
}
