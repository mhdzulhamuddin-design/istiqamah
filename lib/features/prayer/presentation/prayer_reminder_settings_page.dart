import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../models/prayer_log.dart';
import '../services/adhan_player.dart';
import '../services/exact_alarm_status.dart';
import '../services/prayer_notification_service.dart';
import 'peringatan_alarm.dart';

/// Pengaturan Pengingat Sholat.
///
/// Semua preferensi disimpan lokal (SharedPreferences) sehingga tetap
/// berfungsi tanpa internet.
class PrayerReminderSettingsPage extends StatefulWidget {
  const PrayerReminderSettingsPage({super.key});

  @override
  State<PrayerReminderSettingsPage> createState() =>
      _PrayerReminderSettingsPageState();
}

class _PrayerReminderSettingsPageState
    extends State<PrayerReminderSettingsPage> {
  bool _enabled = false;
  bool _before = true;
  bool _after = false;
  int _beforeMinutes = 1;
  int _afterMinutes = 30;
  final Map<String, bool> _perPrayer = {
    for (final n in PrayerNames.all) n: true,
  };
  bool _adhanVibrate = true;
  double _adhanVolume = 1.0;
  bool _loading = true;

  /// true bila perangkat mengizinkan alarm tepat waktu.
  ///
  /// Awalnya bernilai true agar peringatan tidak berkedip muncul lalu
  /// hilang saat halaman dibuka. Diisi [_load] setelah pengecekan.
  bool _alarmDiizinkan = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    var beforeMinutes = prefs.getInt('remind_before_minutes');
    // Migrasi satu kali saja: bawaan lama 10 menit → 1 menit.
    // Setelah flag tersimpan, pilihan pengguna (termasuk 10) dihormati.
    if ((beforeMinutes == null || beforeMinutes == 10) &&
        !(prefs.getBool('remind_before_min_migrated') ?? false)) {
      beforeMinutes = 1;
      await prefs.setInt('remind_before_minutes', 1);
      await prefs.setBool('remind_before_min_migrated', true);
    }
    beforeMinutes ??= 1;
    final int resolvedBeforeMinutes = beforeMinutes;
    final vibrate = await AdhanPlayer.instance.isVibrateEnabled();
    final volume = await AdhanPlayer.instance.getAdzanVolume();
    // Status alarm menentukan apakah notifikasi bisa terlambat.
    final alarmBoleh = await ExactAlarmStatus.status();
    if (!mounted) return;
    setState(() {
      _enabled = prefs.getBool('prayer_notifications') ?? false;
      _before = prefs.getBool('remind_before') ?? true;
      _after = prefs.getBool('remind_after') ?? false;
      _beforeMinutes = resolvedBeforeMinutes;
      _afterMinutes = prefs.getInt('remind_after_minutes') ?? 30;
      for (final n in PrayerNames.all) {
        _perPrayer[n] = prefs.getBool('remind_prayer_$n') ?? true;
      }
      _adhanVibrate = vibrate;
      _adhanVolume = volume;
      _alarmDiizinkan = alarmBoleh;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notifications', _enabled);
    await prefs.setBool('remind_before', _before);
    await prefs.setBool('remind_after', _after);
    await prefs.setInt('remind_before_minutes', _beforeMinutes);
    await prefs.setInt('remind_after_minutes', _afterMinutes);
    for (final n in PrayerNames.all) {
      await prefs.setBool('remind_prayer_$n', _perPrayer[n] ?? true);
    }
    // Minta izin saat diaktifkan agar adzan langsung bisa berbunyi.
    if (_enabled) {
      final granted = await PrayerNotificationService.requestPermissions();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin notifikasi ditolak — aktifkan manual di Pengaturan HP > Aplikasi > Istiqamah > Notifikasi',
            ),
          ),
        );
      }
    }
    // Terapkan penjadwalan notifikasi sekarang juga (tanpa menunggu
    // halaman jadwal dibuka).
    await PrayerNotificationService.rescheduleAll();
    if (mounted) setState(() {});
  }

  Future<void> _pickMinutes({required bool before}) async {
    final current = before ? _beforeMinutes : _afterMinutes;
    var value = current;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(before ? 'Pengingat Sebelum' : 'Pengingat Setelah'),
        content: StatefulBuilder(
          builder: (context, setD) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(terjemahTeks('$value menit')),
              Slider(
                value: value.toDouble(),
                min: 1,
                max: 60,
                divisions: 59,
                activeColor: AppColors.primary,
                onChanged: (v) => setD(() => value = v.round()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: StadiumBorder(),
            ),
            child: Text(terjemahTeks('Simpan')),
          ),
        ],
      ),
    );
    if (ok == true) {
      if (before) {
        _beforeMinutes = value;
      } else {
        _afterMinutes = value;
      }
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.notifications_active_rounded,
            title: 'Pengingat Sholat',
            subtitle: Text(terjemahTeks('Notifikasi lokal, tanpa internet')),
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/settings');
              }
            },
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      AppSpacing.bottomContent,
                    ),
                    children: [
                      if (!_alarmDiizinkan) const PeringatanAlarm(),
                      if (!_alarmDiizinkan) const SizedBox(height: 14),
                      _buildHeroCard(context),
                      const SizedBox(height: 20),
                      const SectionTitle(
                        'Jenis Pengingat',
                        subtitle: 'Pilih kapan notifikasi dikirim',
                      ),
                      const SizedBox(height: 10),
                      ModernCard(
                        radius: 20,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SwitchListTile(
                              value: _before,
                              onChanged: _enabled
                                  ? (v) async {
                                      _before = v;
                                      await _save();
                                    }
                                  : null,
                              title: const Text(
                                'Pengingat sebelum waktu sholat',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '$_beforeMinutes menit sebelum waktu sholat',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedTextColor(context),
                                ),
                              ),
                              secondary: IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                tooltip: 'Ubah menit',
                                onPressed: _enabled
                                    ? () => _pickMinutes(before: true)
                                    : null,
                              ),
                            ),
                            Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.45),
                            ),
                            SwitchListTile(
                              value: _after,
                              onChanged: _enabled
                                  ? (v) async {
                                      _after = v;
                                      await _save();
                                    }
                                  : null,
                              title: const Text(
                                'Pengingat setelah waktu sholat',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '$_afterMinutes menit setelah waktu sholat',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedTextColor(context),
                                ),
                              ),
                              secondary: IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                tooltip: 'Ubah menit',
                                onPressed: _enabled
                                    ? () => _pickMinutes(before: false)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ModernCard(
                        radius: 18,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.quiz_rounded,
                                size: 19,
                                color: AppColors.goldTua,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Konfirmasi otomatis 60 menit setelah waktu '
                                    'sholat: "Apakah kamu sudah sholat?"',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const SectionTitle(
                        'Per Sholat',
                        subtitle: 'Pengingat hanya untuk waktu yang dipilih',
                      ),
                      const SizedBox(height: 10),
                      ModernCard(
                        radius: 20,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final name in PrayerNames.all) ...[
                              SwitchListTile(
                                value: _perPrayer[name] ?? true,
                                secondary: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? 0.18
                                          : 0.09,
                                    ),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    PrayerNames.icon(name),
                                    size: 19,
                                    color: accentColorOnSurface(context),
                                  ),
                                ),
                                onChanged: _enabled
                                    ? (v) async {
                                        _perPrayer[name] = v;
                                        await _save();
                                      }
                                    : null,
                                title: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  switch (_perPrayer[name] ?? true) {
                                    true => 'Ada pengingat saat waktunya',
                                    false => 'Tidak ada pengingat',
                                  },
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mutedTextColor(context),
                                  ),
                                ),
                              ),
                              if (name != PrayerNames.all.last)
                                Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant
                                      .withValues(alpha: 0.45),
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const SectionTitle(
                        'Suara Adzan',
                        subtitle: 'Getaran dan volume saat adzan berbunyi',
                      ),
                      const SizedBox(height: 10),
                      ModernCard(
                        radius: 20,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            SwitchListTile(
                              value: _adhanVibrate,
                              onChanged: (v) async {
                                setState(() => _adhanVibrate = v);
                                await AdhanPlayer.instance.setVibrateEnabled(v);
                              },
                              title: const Text(
                                'Getar saat adzan',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                _adhanVibrate
                                    ? 'HP bergetar berdenyut selama adzan'
                                    : 'Getar mati',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedTextColor(context),
                                ),
                              ),
                              secondary: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? 0.18
                                        : 0.09,
                                  ),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(
                                  Icons.vibration_rounded,
                                  size: 19,
                                  color: accentColorOnSurface(context),
                                ),
                              ),
                            ),
                            Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.45),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 12, 16, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.volume_up_rounded,
                                        color: accentColorOnSurface(context),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Volume Adzan',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${(_adhanVolume * 100).round()}%',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: accentColorOnSurface(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Slider(
                                    value: _adhanVolume,
                                    min: 0,
                                    max: 1,
                                    divisions: 10,
                                    activeColor: AppColors.primary,
                                    label: '${(_adhanVolume * 100).round()}%',
                                    onChanged: (v) async {
                                      setState(() => _adhanVolume = v);
                                      await AdhanPlayer.instance
                                          .setAdzanVolume(v);
                                    },
                                    onChangeEnd: (v) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Volume adzan: ${(v * 100).round()}% — berlaku saat adzan berbunyi',
                                          ),
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Pengingat dikirim berdasarkan jadwal sholat yang '
                        'tersimpan di perangkat. Data tidak dikirim ke mana pun.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: mutedTextColor(context),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  /// Kartu utama: status pengingat + sakelar besar.
  Widget _buildHeroCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final success = isDark ? const Color(0xFF6FD3A0) : const Color(0xFF1E8E5A);

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _enabled
                    ? [AppColors.primary, AppColors.primaryDark]
                    : [
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                      ],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              _enabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              color: _enabled ? Colors.white : mutedTextColor(context),
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Pengingat Sholat',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: (_enabled ? success : mutedTextColor(context))
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        _enabled ? 'Aktif' : 'Nonaktif',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: _enabled ? success : mutedTextColor(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _enabled
                      ? 'Adzan dan pengingat akan berbunyi sesuai jadwal.'
                      : 'Nyalakan agar tidak terlewat waktu sholat.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
                    color: mutedTextColor(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Switch(
            value: _enabled,
            onChanged: (v) async {
              setState(() => _enabled = v);
              await _save();
            },
          ),
        ],
      ),
    );
  }
}
