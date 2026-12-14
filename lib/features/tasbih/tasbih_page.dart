import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/theme.dart';
import '../../core/app_features.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';
import '../activity/activity_service.dart';

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int _count = 0;
  int _target = 33;
  String _selectedDhikr = 'سُبْحَانَ اللَّهِ';

  final List<Map<String, String>> _dhikrList = [
    {
      'arabic': 'سُبْحَانَ اللَّهِ',
      'latin': 'Subhanallah',
      'meaning': 'Maha Suci Allah'
    },
    {
      'arabic': 'الْحَمْدُ لِلَّهِ',
      'latin': 'Alhamdulillah',
      'meaning': 'Segala puji bagi Allah'
    },
    {
      'arabic': 'اللَّهُ أَكْبَرُ',
      'latin': 'Allahu Akbar',
      'meaning': 'Allah Maha Besar'
    },
    {
      'arabic': 'لَا إِلَٰهَ إِلَّا اللَّهُ',
      'latin': 'La Ilaha Illallah',
      'meaning': 'Tidak ada tuhan selain Allah'
    },
    {
      'arabic': 'أَسْتَغْفِرُ اللَّهَ',
      'latin': 'Astaghfirullah',
      'meaning': 'Saya memohon ampun kepada Allah'
    },
    {
      'arabic': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      'latin': 'La Hawla Wala Quwwata Illa Billah',
      'meaning': 'Tidak ada daya dan kekuatan kecuali dengan Allah'
    },
  ];

  /// True saat dialog penyelesaian untuk target saat ini sudah pernah
  /// ditampilkan, supaya tidak muncul lagi di setiap ketukan berikutnya.
  bool _completionShown = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    // Ada jeda platform channel di sini, jadi halaman bisa sudah ditutup
    // sebelum nilainya sampai. Tanpa pengecekan mounted, Flutter melempar
    // "setState() called after dispose()".
    if (!mounted) return;
    setState(() {
      _count = prefs.getInt('tasbih_count') ?? 0;
      // Nilai korup (0 atau negatif) pernah membuat persentase menjadi NaN/
      // Infinity dan merusak tampilan progres. Jepit ke nilai wajar.
      final targetTersimpan = prefs.getInt('tasbih_target') ?? 33;
      _target = targetTersimpan > 0 ? targetTersimpan : 33;
      _selectedDhikr = prefs.getString('tasbih_dhikr') ?? 'سُبْحَانَ اللَّهِ';
      // Sesaat setelah app ditutup lalu dibuka, [_count] masih di atas
      // [_target]. Tanpa ini, ketukan pertama langsung memicu dialog
      // "Alhamdulillah" padahal belum ada dzikir baru.
      _completionShown = _count >= _target;
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tasbih_count', _count);
    await prefs.setInt('tasbih_target', _target);
    await prefs.setString('tasbih_dhikr', _selectedDhikr);
  }

  void _increment() {
    HapticFeedback.lightImpact();
    setState(() => _count++);
    _savePreferences();
    // Catat ke dashboard Aktivitas Hari Ini.
    ActivityService.recordDzikir(1);

    // Dialog ini hanya boleh muncul sekali per siklus target. Tanpa
    // [_completionShown], setiap ketukan berikutnya memunculkannya lagi, dan
    // karena [_count] tersimpan di atas [_target], ketukan pertama setelah
    // aplikasi dibuka kembali juga langsung memicu dialog.
    if (_count >= _target && !_completionShown) {
      _completionShown = true;
      HapticFeedback.heavyImpact();
      _showCompletionDialog();
    }
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _count = 0;
      _completionShown = false;
    });
    _savePreferences();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.xl)),
        title: const Text('Alhamdulillah!'),
        content: Text('Anda telah menyelesaikan $_target kali tasbih.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _reset();
            },
            child: const Text('Mulai Lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showDhikrSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: mutedTextColor(context).withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Pilih Dzikir',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  // Inset tombol navigasi sistem ditambahkan manual karena
                  // padding eksplisit menggantikan penanganan otomatis.
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  itemCount: _dhikrList.length,
                  itemBuilder: (context, index) {
                    final dhikr = _dhikrList[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md)),
                      title: Text(
                        dhikr['arabic']!,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(fontSize: 18),
                      ),
                      subtitle: Text('${dhikr['latin']} - ${dhikr['meaning']}'),
                      trailing: _selectedDhikr == dhikr['arabic']
                          ? Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () {
                        setState(() => _selectedDhikr = dhikr['arabic']!);
                        _savePreferences();
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTargetSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: mutedTextColor(context).withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pilih Target',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [33, 50, 100, 200, 500, 1000]
                  .map((target) => ChoiceChip(
                        label: Text('$target'),
                        selected: _target == target,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _target = target);
                            _savePreferences();
                            Navigator.pop(context);
                          }
                        },
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final targetAman = _target > 0 ? _target : 33;
    final progress = (_count / targetAman).clamp(0.0, 1.0).toDouble();
    final persen = (progress * 100).round();
    final selected = _dhikrList.firstWhere(
      (d) => d['arabic'] == _selectedDhikr,
      orElse: () => _dhikrList.first,
    );

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.radio_button_checked_rounded,
            iconAsset: AppIconAssets.tasbih,
            eyebrow: strings(context).tasbihEyebrow,
            title: strings(context).tasbihPage,
            actions: [
              IconButton(
                onPressed: _reset,
                tooltip: 'Reset',
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: ModernCard(
              dark: true,
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 9,
                            strokeCap: StrokeCap.round,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.13),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.goldLight,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_count',
                              style: const TextStyle(
                                fontSize: 27,
                                height: 1,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.8,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '/ $_target',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.62),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'HITUNGAN DZIKIR',
                          style: TextStyle(
                            fontSize: 9.5,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$persen% selesai',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.flag_rounded,
                              size: 14,
                              color: AppColors.goldLight,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Target $_target kali',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.76),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Progres tersimpan otomatis',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.50),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Kartu dzikir utama, seluruh area dapat diketuk.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ModernCard(
                radius: 24,
                onTap: _increment,
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Text(
                            'DZIKIR PILIHAN',
                            style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 0.9,
                              fontWeight: FontWeight.w800,
                              color: accentColorOnSurface(context),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            _selectedDhikr,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                              height: 1.6,
                              fontFamilyFallback: kFontCadanganArab,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selected['latin'] ?? '',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected['meaning'] ?? '',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: mutedTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app_rounded,
                              size: 16,
                              color: accentColorOnSurface(context),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Ketuk untuk menghitung',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: accentColorOnSurface(context),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Kontrol dzikir, target, dan reset.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: ModernCard(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _controlButton(
                      icon: Icons.list_rounded,
                      label: 'Dzikir',
                      onTap: _showDhikrSelector,
                    ),
                  ),
                  _controlDivider(context),
                  Expanded(
                    child: _controlButton(
                      icon: Icons.flag_rounded,
                      label: 'Target',
                      onTap: _showTargetSelector,
                    ),
                  ),
                  _controlDivider(context),
                  Expanded(
                    child: _controlButton(
                      icon: Icons.refresh_rounded,
                      label: 'Reset',
                      onTap: _reset,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final primary = accentColorOnSurface(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.13),
                ),
              ),
              child: Icon(icon, size: 21, color: primary),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: bodyTextColor(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controlDivider(BuildContext context) {
    return Container(
      width: 1,
      height: 38,
      color:
          Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.55),
    );
  }
}
