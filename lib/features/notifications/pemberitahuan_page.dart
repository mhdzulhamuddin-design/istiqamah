import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../prayer/providers/prayer_provider.dart';
import '../prayer/services/prayer_notification_service.dart';
import 'pemberitahuan_service.dart';

/// Pusat pemberitahuan.
///
/// Halaman ini menggantikan pintasan Pengaturan di kanan atas beranda.
/// Isinya berasal dari jadwal sholat lokal dan preferensi pengingat, jadi
/// tetap berfungsi tanpa internet.
class PemberitahuanPage extends StatefulWidget {
  const PemberitahuanPage({super.key});

  @override
  State<PemberitahuanPage> createState() => _PemberitahuanPageState();
}

class _PemberitahuanPageState extends State<PemberitahuanPage> {
  final PemberitahuanService _service = PemberitahuanService.instance;

  bool _memuat = true;
  bool _pengingatAktif = false;

  /// Filter ringan: menampilkan semua entri atau hanya yang belum dibaca.
  bool _hanyaBelumDibaca = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    await _service.muat();
    if (prayerProvider.times.isEmpty) {
      await prayerProvider.loadToday();
    }
    await _service.sinkronkanJadwalSholat(prayerProvider.times);
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _pengingatAktif = prefs.getBool('prayer_notifications') ?? false;
      _memuat = false;
    });
  }

  /// Tarik-untuk-menyegarkan: muat ulang jadwal lalu sinkronkan kotak masuk.
  Future<void> _segarkan() async {
    await prayerProvider.loadToday();
    await _service.sinkronkanJadwalSholat(prayerProvider.times);
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _pengingatAktif = prefs.getBool('prayer_notifications') ?? false;
    });
  }

  Future<void> _bukaPengaturanPengingat() async {
    await context.push('/prayer-reminders');
    if (!mounted) return;
    await _segarkan();
  }

  /// Aktifkan/matikan pengingat langsung dari kartu status.
  ///
  /// Ikon lonceng di kartu ini tidak lagi sekadar hiasan: sakelar di
  /// sebelahnya menyimpan preferensi dan menjadwalkan ulang notifikasi.
  Future<void> _ubahPengingat(bool aktif) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notifications', aktif);

    if (aktif) {
      final diizinkan = await PrayerNotificationService.requestPermissions();
      if (!diizinkan && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin notifikasi ditolak — aktifkan lewat Pengaturan HP > '
              'Aplikasi > Istiqamah > Notifikasi.',
            ),
          ),
        );
      }
    }

    await PrayerNotificationService.rescheduleAll();
    if (!mounted) return;
    setState(() => _pengingatAktif = aktif);
    await _segarkan();
  }

  Future<void> _buka(Pemberitahuan p) async {
    await _service.tandaiDibaca(p.id);
    if (!mounted) return;
    final rute = p.rute;
    if (rute != null) await context.push(rute);
  }

  /// Hapus satu entri lewat geser, dengan opsi urungkan.
  Future<void> _hapusSatu(Pemberitahuan p) async {
    await _service.hapus(p.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(terjemahTeks('"${p.judul}" dihapus')),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => _service.tambahBanyak([p]),
          ),
        ),
      );
  }

  Future<void> _hapusSemua() async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(terjemahTeks('Hapus semua pemberitahuan?')),
        content: const Text(
          'Riwayat pemberitahuan di perangkat ini akan dihapus. '
          'Pengingat sholat tetap berjalan sesuai pengaturan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(terjemahTeks('Hapus')),
          ),
        ],
      ),
    );
    if (setuju != true) return;

    final sebelum = List<Pemberitahuan>.of(_service.daftar.value);
    await _service.hapusSemua();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(terjemahTeks('Semua pemberitahuan dihapus')),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => _service.tambahBanyak(sebelum),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _segarkan,
              child: ValueListenableBuilder<List<Pemberitahuan>>(
                valueListenable: _service.daftar,
                builder: (context, semua, _) {
                  final item = _hanyaBelumDibaca
                      ? semua.where((p) => !p.dibaca).toList()
                      : semua;

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      AppSpacing.bottomContentWithSafeArea(context),
                    ),
                    children: [
                      _kartuStatus(),
                      const SizedBox(height: 16),
                      _filterBar(semua),
                      const SizedBox(height: 18),
                      if (_memuat)
                        const SizedBox(
                          height: 240,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (item.isEmpty)
                        _kosong(context, semua.isEmpty)
                      else
                        ..._daftar(context, item),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : scheme.surface;
    final titleColor = isDark ? AppColors.textLight : AppColors.textDark;
    final top = MediaQuery.of(context).padding.top;

    const radius = BorderRadius.vertical(bottom: Radius.circular(28));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, top + 8, 12, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _headerButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Kembali',
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/'),
                  ),
                  const Spacer(),
                  _headerButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'Atur pengingat sholat',
                    onPressed: _bukaPengaturanPengingat,
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<int>(
                    valueListenable: _service.belumDibaca,
                    builder: (context, jumlah, _) => _headerButton(
                      icon: Icons.done_all_rounded,
                      tooltip: jumlah == 0
                          ? 'Semua sudah dibaca'
                          : 'Tandai semua dibaca',
                      onPressed:
                          jumlah == 0 ? null : _service.tandaiSemuaDibaca,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<List<Pemberitahuan>>(
                    valueListenable: _service.daftar,
                    builder: (context, item, _) => _headerButton(
                      icon: Icons.delete_sweep_outlined,
                      tooltip: item.isEmpty
                          ? 'Tidak ada yang bisa dihapus'
                          : 'Hapus semua pemberitahuan',
                      onPressed: item.isEmpty ? null : _hapusSemua,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ValueListenableBuilder<List<Pemberitahuan>>(
                  valueListenable: _service.daftar,
                  builder: (context, item, _) {
                    final belum = item.where((p) => !p.dibaca).length;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pemberitahuan',
                          style: TextStyle(
                            fontSize: 26,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _headerPill(
                              icon: Icons.inbox_rounded,
                              label: '${item.length} total',
                            ),
                            _headerPill(
                              icon: Icons.mark_email_unread_rounded,
                              label: '$belum belum dibaca',
                              highlight: belum > 0,
                            ),
                          ],
                        ),
                      ],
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

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    final aktif = onPressed != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : AppColors.primary;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark
            ? Colors.white.withValues(alpha: aktif ? 0.16 : 0.07)
            : AppColors.primary.withValues(alpha: aktif ? 0.12 : 0.05),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: foreground.withValues(alpha: aktif ? 1 : 0.35),
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerPill({
    required IconData icon,
    required String label,
    bool highlight = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? Colors.white : AppColors.primary;
    final muted = mutedTextColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: highlight ? 0.20 : 0.12)
            : AppColors.primary.withValues(alpha: highlight ? 0.14 : 0.06),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.14)
              : AppColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: highlight ? accent : muted,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: highlight ? accent : muted,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Kartu status pengingat
  // ---------------------------------------------------------------------------

  /// Kartu status pengingat: sakelar untuk mengaktifkan, dan area kartu
  /// lainnya membuka pengaturan lengkap.
  Widget _kartuStatus() {
    final primary = AppColors.primary;
    const gold = AppColors.gold;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final aktif = _pengingatAktif;
    final radius = BorderRadius.circular(AppRadius.xl);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withValues(alpha: isDark ? 0.18 : 0.10),
            gold.withValues(alpha: isDark ? 0.08 : 0.05),
          ],
        ),
        borderRadius: radius,
        border: Border.all(color: primary.withValues(alpha: 0.18)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: primary.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _bukaPengaturanPengingat,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        primary.withValues(alpha: 0.24),
                        primary.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    aktif
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    color: primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        aktif
                            ? 'Pengingat sholat aktif'
                            : 'Pengingat sholat belum aktif',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        aktif
                            ? 'Ketuk kartu untuk mengubah waktu pengingat'
                            : 'Aktifkan agar tidak melewatkan waktu sholat',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Switch(
                  value: aktif,
                  onChanged: _ubahPengingat,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Filter
  // ---------------------------------------------------------------------------

  Widget _filterBar(List<Pemberitahuan> semua) {
    final belum = semua.where((p) => !p.dibaca).length;
    return Row(
      children: [
        _filterChip(
          label: 'Semua',
          icon: Icons.inbox_rounded,
          jumlah: semua.length,
          selected: !_hanyaBelumDibaca,
          onTap: () => setState(() => _hanyaBelumDibaca = false),
        ),
        const SizedBox(width: 8),
        _filterChip(
          label: 'Belum dibaca',
          icon: Icons.mark_email_unread_rounded,
          jumlah: belum,
          selected: _hanyaBelumDibaca,
          onTap: () => setState(() => _hanyaBelumDibaca = true),
        ),
      ],
    );
  }

  Widget _filterChip({
    required String label,
    required IconData icon,
    required int jumlah,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final primary = AppColors.primary;
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.full);

    return Material(
      color: selected ? primary : scheme.surface,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected
                  ? primary
                  : scheme.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : primary,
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
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '$jumlah',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daftar
  // ---------------------------------------------------------------------------

  /// Susun entri per hari supaya riwayat beberapa hari tetap mudah dibaca.
  List<Widget> _daftar(BuildContext context, List<Pemberitahuan> item) {
    final grup = <String, List<Pemberitahuan>>{};
    for (final p in item) {
      grup.putIfAbsent(_labelHari(p.waktu), () => []).add(p);
    }

    final hasil = <Widget>[];
    for (final entry in grup.entries) {
      if (hasil.isNotEmpty) hasil.add(const SizedBox(height: 20));
      hasil.add(_judulHari(context, entry.key, entry.value.length));
      hasil.add(const SizedBox(height: 10));
      for (final p in entry.value) {
        hasil.add(_kartuItem(context, p));
        hasil.add(const SizedBox(height: 8));
      }
    }
    return hasil;
  }

  Widget _judulHari(BuildContext context, String label, int jumlah) {
    final primary = AppColors.primary;
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
            color: mutedTextColor(context),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            '$jumlah',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Divider(
            height: 1,
            color: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }

  Widget _kartuItem(BuildContext context, Pemberitahuan p) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warna = switch (p.jenis) {
      JenisPemberitahuan.waktuSholat => AppColors.primary,
      JenisPemberitahuan.pengingat => AppColors.goldTua,
      JenisPemberitahuan.info => scheme.onSurfaceVariant,
    };
    final radius = BorderRadius.circular(AppRadius.xl);

    final aksiIcon = p.rute != null
        ? Icons.arrow_forward_rounded
        : (p.dibaca ? Icons.check_rounded : Icons.done_rounded);
    final aksiTooltip = p.rute != null
        ? 'Buka detail'
        : (p.dibaca ? 'Sudah dibaca' : 'Tandai sudah dibaca');

    return Dismissible(
      key: ValueKey(p.id),
      direction: DismissDirection.endToStart,
      background: _latarHapus(radius),
      onDismissed: (_) => _hapusSatu(p),
      child: Material(
        color: p.dibaca
            ? scheme.surface
            : Color.alphaBlend(
                warna.withValues(alpha: isDark ? 0.10 : 0.055),
                scheme.surface,
              ),
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _buka(p),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: p.dibaca
                    ? scheme.outlineVariant.withValues(alpha: 0.55)
                    : warna.withValues(alpha: 0.28),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        warna.withValues(alpha: 0.22),
                        warna.withValues(alpha: 0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(_ikon(p.jenis), color: warna, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              p.judul,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.3,
                                fontWeight: p.dibaca
                                    ? FontWeight.w600
                                    : FontWeight.w800,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!p.dibaca) ...[
                            Container(
                              margin: const EdgeInsets.only(top: 5),
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest
                                  .withValues(alpha: 0.55),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              _jamEntri(p.waktu),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: mutedTextColor(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.isi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: mutedTextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // Tombol aksi: membuka detail bila ada rute, atau menandai
                // sudah dibaca untuk entri informasi.
                IconButton(
                  tooltip: aksiTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed:
                      (p.rute == null && p.dibaca) ? null : () => _buka(p),
                  style: IconButton.styleFrom(
                    backgroundColor: warna.withValues(alpha: 0.10),
                    minimumSize: const Size(32, 32),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(aksiIcon, size: 17, color: warna),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _latarHapus(BorderRadius radius) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFFC62828),
          borderRadius: radius,
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
            SizedBox(width: 6),
            Text(
              'Hapus',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );

  Widget _kosong(BuildContext context, bool benarBenarKosong) {
    final primary = AppColors.primary;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final judul = benarBenarKosong
        ? 'Belum ada pemberitahuan'
        : 'Tidak ada yang belum dibaca';
    final keterangan = benarBenarKosong
        ? 'Pemberitahuan waktu sholat dan pengingat akan muncul di sini '
            'setelah jadwal sholat hari ini tersedia.'
        : 'Semua pemberitahuan sudah Anda baca. '
            'Buka tab Semua untuk melihat riwayatnya.';

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.05),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primary.withValues(alpha: 0.18),
                      primary.withValues(alpha: 0.05),
                    ],
                  ),
                ),
                child: Icon(
                  benarBenarKosong
                      ? Icons.notifications_none_rounded
                      : Icons.mark_email_read_rounded,
                  size: 34,
                  color: primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            keterangan,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 20),
          if (!benarBenarKosong) ...[
            FilledButton.icon(
              onPressed: () => setState(() => _hanyaBelumDibaca = false),
              icon: Icon(Icons.inbox_rounded, size: 18),
              label: Text(terjemahTeks('Lihat Semua')),
              style: _tombolUtama(primary),
            ),
            const SizedBox(height: 4),
            TextButton.icon(
              onPressed: _bukaPengaturanPengingat,
              icon: Icon(Icons.tune_rounded, size: 17, color: primary),
              label: Text(
                'Atur Pengingat',
                style: TextStyle(color: primary, fontWeight: FontWeight.w600),
              ),
            ),
          ] else
            FilledButton.icon(
              onPressed: _bukaPengaturanPengingat,
              icon: Icon(Icons.alarm_rounded, size: 18),
              label: Text(terjemahTeks('Atur Pengingat Sholat')),
              style: _tombolUtama(primary),
            ),
        ],
      ),
    );
  }

  ButtonStyle _tombolUtama(Color primary) => FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      );

  // ---------------------------------------------------------------------------
  // Utilitas
  // ---------------------------------------------------------------------------

  IconData _ikon(JenisPemberitahuan jenis) => switch (jenis) {
        JenisPemberitahuan.waktuSholat => Icons.mosque_rounded,
        JenisPemberitahuan.pengingat => Icons.alarm_rounded,
        JenisPemberitahuan.info => Icons.info_outline_rounded,
      };

  String _labelHari(DateTime waktu) {
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final hari = DateTime(waktu.year, waktu.month, waktu.day);
    final selisih = hariIni.difference(hari).inDays;
    if (selisih == 0) return 'Hari Ini';
    if (selisih == 1) return 'Kemarin';
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(waktu);
  }

  String _jamEntri(DateTime waktu) {
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final hari = DateTime(waktu.year, waktu.month, waktu.day);
    final jam = DateFormat('HH:mm').format(waktu);
    if (hari == hariIni) return jam;
    return '${DateFormat('d MMM', 'id_ID').format(waktu)}, $jam';
  }
}
