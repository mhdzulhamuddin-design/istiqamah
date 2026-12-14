import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_features.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../ads/banner_iklan.dart';
import 'doa_repository.dart';

class DoaPage extends StatelessWidget {
  const DoaPage({super.key});

  static const List<Map<String, dynamic>> doaList = [
    {
      'title': 'Doa Sebelum Makan',
      'arabic':
          'اللَّهُمَّ بَارِكْ لَنَا فِيمَا رَزَقْتَنَا وَقِنَا عَذَابَ النَّارِ',
      'translation':
          'Ya Allah, berkahilah kami dalam rezeki yang telah Engkau berikan dan peliharalah kami dari siksa api neraka.',
      'source': 'HR. Abu Dawud',
      'icon': Icons.restaurant,
    },
    {
      'title': 'Doa Sesudah Makan',
      'arabic':
          'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ',
      'translation':
          'Segala puji bagi Allah yang telah memberi makan dan minum kepada kami serta menjadikan kami orang-orang Islam.',
      'source': 'HR. Abu Dawud',
      'icon': Icons.check_circle_outline,
    },
    {
      'title': 'Doa Sebelum Tidur',
      'arabic': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      'translation': 'Dengan nama-Mu ya Allah, aku mati dan aku hidup.',
      'source': 'HR. Bukhari',
      'icon': Icons.bedtime_outlined,
    },
    {
      'title': 'Doa Bangun Tidur',
      'arabic':
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      'translation':
          'Segala puji bagi Allah yang telah menghidupkan kami setelah mematikan kami dan kepada-Nya kami dibangkitkan.',
      'source': 'HR. Bukhari',
      'icon': Icons.wb_sunny_outlined,
    },
    {
      'title': 'Doa Masuk Rumah',
      'arabic':
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ الْمَوْلِجِ وَخَيْرَ الْمَخْرَجِ بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
      'translation':
          'Ya Allah, sesungguhnya aku memohon kepada-Mu kebaikan tempat masuk dan kebaikan tempat keluar. Dengan nama Allah kami masuk dan dengan nama Allah kami keluar dan kepada Allah Tuhan kami, kami bertawakkal.',
      'source': 'HR. Abu Dawud',
      'icon': Icons.login,
    },
    {
      'title': 'Doa Keluar Rumah',
      'arabic':
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      'translation':
          'Dengan nama Allah, aku bertawakkal kepada Allah dan tidak ada daya dan kekuatan kecuali dengan pertolongan Allah.',
      'source': 'HR. Abu Dawud & Tirmidzi',
      'icon': Icons.logout,
    },
    {
      'title': 'Doa Masuk Masjid',
      'arabic': 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      'translation': 'Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu.',
      'source': 'HR. Muslim',
      'icon': Icons.mosque_outlined,
    },
    {
      'title': 'Doa Keluar Masjid',
      'arabic': 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
      'translation':
          'Ya Allah, sesungguhnya aku memohon kepada-Mu sebagian dari karunia-Mu.',
      'source': 'HR. Muslim',
      'icon': Icons.exit_to_app,
    },
    {
      'title': 'Doa Naik Kendaraan',
      'arabic':
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
      'translation':
          'Maha suci Allah yang telah menundukkan kendaraan ini untuk kami, dan sebelumnya kami tidak mampu menguasainya. Dan sesungguhnya kami akan kembali kepada Tuhan kami.',
      'source': 'QS. Az-Zukhruf: 13-14',
      'icon': Icons.directions_car,
    },
    {
      'title': 'Doa Ketika Hujan',
      'arabic': 'اللَّهُمَّ صَيِّبًا نَافِعًا',
      'translation': 'Ya Allah, turunkanlah hujan yang bermanfaat.',
      'source': 'HR. Bukhari',
      'icon': Icons.water_drop_outlined,
    },
    {
      'title': 'Doa Setelah Hujan',
      'arabic': 'مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ',
      'translation': 'Kami diberi hujan karena karunia dan rahmat Allah.',
      'source': 'HR. Bukhari',
      'icon': Icons.cloud_done,
    },
    {
      'title': 'Doa Ketika Petir',
      'arabic':
          'سُبْحَانَ الَّذِي يُسَبِّحُ الرَّعْدُ بِحَمْدِهِ وَالْمَلَائِكَةُ مِنْ خِيفَتِهِ',
      'translation':
          'Maha suci Allah yang bertasbih petir dengan memuji-Nya, dan para malaikat takut kepada-Nya.',
      'source': 'HR. Muslim',
      'icon': Icons.flash_on,
    },
    {
      'title': 'Doa Minta Hujan',
      'arabic':
          'اللَّهُمَّ أَسْقِنَا غَيْثًا مُغِيثًا مَرِيئًا مَرِيعًا نَافِعًا غَيْرَ ضَارٍ عَاجِلًا غَيْرَ آجِلٍ',
      'translation':
          'Ya Allah, berilah kami hujan yang bermanfaat, yang menyuburkan, yang tidak membahayakan, yang segera dan tidak ditunda.',
      'source': 'HR. Abu Dawud',
      'icon': Icons.cloud_outlined,
    },
    {
      'title': 'Doa Ketika Angin Kencang',
      'arabic':
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا وَأَعُوذُ بِكَ مِنْ شَرِّهَا',
      'translation':
          'Ya Allah, sesungguhnya aku memohon kepada-Mu kebaikan angin ini dan berlindung kepada-Mu dari keburukannya.',
      'source': 'HR. Muslim',
      'icon': Icons.air,
    },
    {
      'title': 'Doa Ketika Gempa',
      'arabic':
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
      'translation':
          'Ya Allah, sesungguhnya aku memohon kepada-Mu kesehatan di dunia dan di akhirat.',
      'source': 'HR. Ibnu Majah',
      'icon': Icons.vibration,
    },
    {
      'title': 'Doa Ketika Sakit',
      'arabic':
          'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَاسَ اشْفِ أَنْتَ الشَّافِي لَا شِفَاءَ إِلَّا شِفَاؤُكَ شِفَاءً لَا يُغَادِرُ سَقَمًا',
      'translation':
          'Ya Allah, Tuhan manusia, hilangkanlah penyakitnya, sembuhilah, Engkaulah Yang Menyembuhkan, tidak ada kesembuhan kecuali kesembuhan dari-Mu, kesembuhan yang tidak menyisakan penyakit.',
      'source': 'HR. Bukhari & Muslim',
      'icon': Icons.healing,
    },
    {
      'title': 'Doa Mengunjungi Sakit',
      'arabic': 'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
      'translation': 'Tidak apa-apa, semoga menjadi pembersih, insya Allah.',
      'source': 'HR. Bukhari',
      'icon': Icons.local_hospital,
    },
    {
      'title': 'Doa Ketika Takut',
      'arabic':
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ وَالْبُخْلِ وَالْجُبْنِ وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
      'translation':
          'Ya Allah, aku berlindung kepada-Mu dari kegelisahan dan kesedihan, dari kelemahan dan kemalasan, dari ketakutan dan kekikiran, dari beban utang dan dari tekanan orang-orang.',
      'source': 'HR. Bukhari',
      'icon': Icons.shield_outlined,
    },
    {
      'title': 'Doa Ketika Bahagia',
      'arabic':
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
      'translation':
          'Ya Allah, aku memohon kepada-Mu ilmu yang bermanfaat, rezeki yang baik, dan amal yang diterima.',
      'source': 'HR. Ibnu Majah',
      'icon': Icons.celebration_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: pageBackgroundColor(context),
        appBar: null,
        body: Column(
          children: [
            AppPageHeader(
              icon: AppFeatures.doaIcon,
              iconAsset: AppIconAssets.doa,
              eyebrow: strings(context).doaEyebrow,
              title: strings(context).doaPage,
              bottom: TabBar(
                tabs: [
                  Tab(text: strings(context).terjemah('Doa Harian')),
                  Tab(text: strings(context).terjemah('Doa Online')),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _LocalDoaList(),
                  _OnlineDoaList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab 1: daftar doa bawaan (tersimpan di aplikasi, selalu tersedia offline).
class _LocalDoaList extends StatelessWidget {
  const _LocalDoaList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
          16, 8, 16, AppSpacing.bottomContentWithSafeArea(context)),
      // +1 untuk banner di akhir daftar doa.
      itemCount: DoaPage.doaList.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == DoaPage.doaList.length) {
          return const BannerIklan();
        }
        final doa = DoaPage.doaList[index];
        return _doaCard(context, doa);
      },
    );
  }
}

/// Tab 2: daftar doa dari internet (108 doa, dengan pencarian, filter
/// sumber, dan cache offline).
class _OnlineDoaList extends StatefulWidget {
  const _OnlineDoaList();

  @override
  State<_OnlineDoaList> createState() => _OnlineDoaListState();
}

class _OnlineDoaListState extends State<_OnlineDoaList>
    with AutomaticKeepAliveClientMixin {
  List<OnlineDoa> _items = [];
  bool _loading = true;
  bool _fromCache = false;
  String _error = '';
  String _query = '';
  String _source = 'semua';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (refresh && mounted) setState(() => _loading = true);
    try {
      final items = await DoaRepository.fetchOnlineDoas();
      if (!mounted) return;
      setState(() {
        _items = items;
        _fromCache = false;
        _error = '';
        _loading = false;
      });
    } catch (_) {
      final cached = await DoaRepository.loadCachedDoas();
      if (!mounted) return;
      setState(() {
        _items = cached;
        _fromCache = cached.isNotEmpty;
        _error = cached.isEmpty ? 'Periksa koneksi internet Anda' : '';
        _loading = false;
      });
    }
  }

  List<OnlineDoa> get _filtered {
    final q = _query.trim().toLowerCase();
    return [
      for (final d in _items)
        if ((_source == 'semua' || d.source == _source) &&
            (q.isEmpty ||
                d.judul.toLowerCase().contains(q) ||
                d.artinya.toLowerCase().contains(q)))
          d,
    ];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty && _items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ModernCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.09),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 27,
                    color: accentColorOnSurface(context),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'Doa online belum bisa dimuat',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _error,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: mutedTextColor(context),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    setState(() => _loading = true);
                    _load();
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final filtered = _filtered;
    return RefreshIndicator(
      onRefresh: () => _load(refresh: true),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, AppSpacing.bottomContentWithSafeArea(context)),
        children: [
          if (_fromCache)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(
                  alpha: Theme.of(context).brightness == Brightness.dark
                      ? 0.14
                      : 0.09,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.26),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.offline_bolt_rounded,
                    size: 18,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.goldLight
                        : AppColors.goldTua,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mode offline — menampilkan doa tersimpan. '
                      'Tarik ke bawah untuk memuat ulang.',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.4,
                        color: bodyTextColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          TextField(
            decoration: InputDecoration(
              hintText: 'Cari doa…',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.55),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.55),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: accentColorOnSurface(context),
                  width: 1.4,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('semua', 'Semua'),
                for (final s in DoaRepository.sources)
                  _filterChip(s, _labelOf(s)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '${filtered.length} doa ditemukan',
              style: TextStyle(
                fontSize: 12,
                color: mutedTextColor(context),
              ),
            ),
          ),
          if (filtered.isEmpty)
            ModernCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.09),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 25,
                      color: accentColorOnSurface(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tidak ada doa yang cocok',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Coba kata kunci lain atau pilih sumber doa yang berbeda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: mutedTextColor(context),
                    ),
                  ),
                ],
              ),
            )
          else
            for (final doa in filtered) ...[
              _onlineCard(context, doa),
              const SizedBox(height: 12),
            ],
          // Iklan di akhir daftar doa online.
          const BannerIklan(),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _source == value;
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
          onTap: () => setState(() => _source = value),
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
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _labelOf(String source) => switch (source) {
        'quran' => 'Al-Qur\u2019an',
        'hadits' => 'Hadits',
        'harian' => 'Harian',
        'ibadah' => 'Ibadah',
        'haji' => 'Haji',
        'pilihan' => 'Pilihan',
        _ => 'Lainnya',
      };

  static IconData _iconOf(String source) => switch (source) {
        'quran' => Icons.menu_book,
        'hadits' => Icons.verified_outlined,
        'harian' => Icons.wb_sunny_outlined,
        'ibadah' => Icons.mosque_outlined,
        'haji' => Icons.flight_takeoff,
        'pilihan' => Icons.star_outline,
        _ => Icons.more_horiz,
      };
}

Widget _doaCard(BuildContext context, Map<String, dynamic> doa) {
  final icon = doa['icon'] as IconData;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final primary = accentColorOnSurface(context);
  final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

  return ModernCard(
    radius: 20,
    padding: const EdgeInsets.all(16),
    onTap: () => _showDoaDetail(context, doa),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color:
                    AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.09),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.12),
                ),
              ),
              child: Icon(icon, color: primary, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    doa['title'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      letterSpacing: -0.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doa['source'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: mutedTextColor(context),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: isDark ? 0.24 : 0.10),
            ),
          ),
          child: Text(
            doa['arabic'],
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 19,
              height: 1.8,
              fontWeight: FontWeight.w500,
              fontFamilyFallback: kFontCadanganArab,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          doa['translation'],
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: bodyTextColor(context),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

Widget _onlineCard(BuildContext context, OnlineDoa doa) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final primary = accentColorOnSurface(context);
  final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

  return ModernCard(
    radius: 20,
    padding: const EdgeInsets.all(16),
    onTap: () => _showOnlineDetail(context, doa),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color:
                    AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.09),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.12),
                ),
              ),
              child: Icon(
                _OnlineDoaListState._iconOf(doa.source),
                color: primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    doa.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      letterSpacing: -0.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doa.sourceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: mutedTextColor(context),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: isDark ? 0.24 : 0.10),
            ),
          ),
          child: Text(
            doa.arab,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 19,
              height: 1.8,
              fontWeight: FontWeight.w500,
              fontFamilyFallback: kFontCadanganArab,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          doa.artinya,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: bodyTextColor(context),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

void _showDoaDetail(BuildContext context, Map<String, dynamic> doa) {
  _showSheet(
    context,
    title: '${doa['title']}',
    source: '${doa['source']}',
    arabic: '${doa['arabic']}',
    latin: '',
    translation: '${doa['translation']}',
    ayat: '',
  );
}

void _showOnlineDetail(BuildContext context, OnlineDoa doa) {
  _showSheet(
    context,
    title: doa.judul,
    source: doa.sourceLabel,
    arabic: doa.arab,
    latin: doa.latin,
    translation: doa.artinya,
    ayat: doa.ayat,
  );
}

void _showSheet(
  BuildContext context, {
  required String title,
  required String source,
  required String arabic,
  required String latin,
  required String translation,
  required String ayat,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  // Tema-aware, bukan abu-abu tetap: di tema gelap batang ini
                  // hampir menghilang kalau warnanya tidak ikut berubah.
                  color: mutedTextColor(context).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              source,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.goldLight
                    : AppColors.goldTua,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.07),
                    AppColors.gold.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.12),
                ),
              ),
              child: Text(
                arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 24,
                  height: 2.0,
                  fontWeight: FontWeight.w500,
                  fontFamilyFallback: kFontCadanganArab,
                ),
              ),
            ),
            if (latin.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Latin:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: accentColorOnSurface(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                latin,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.8,
                  fontStyle: FontStyle.italic,
                  color: bodyTextColor(context),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Terjemahan:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: accentColorOnSurface(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              translation,
              style: TextStyle(
                fontSize: 15,
                height: 1.8,
                color: bodyTextColor(context),
              ),
            ),
            if (ayat.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Ayat Terkait:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: accentColorOnSurface(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ayat,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 18,
                  height: 1.8,
                  color: bodyTextColor(context),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
