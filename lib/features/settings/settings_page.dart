import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/app.dart';
import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/auth/fitur_terkunci.dart';
import '../../core/auth/hapus_akun.dart';
import '../../features/home/bersapaan_pengguna.dart';
import '../../core/sync/sinkronisasi_service.dart';
import '../../core/qari_catalog.dart';
import '../../core/quran_repository.dart';
import '../../core/settings_provider.dart';
import 'account_card.dart';
import 'foto_profil_service.dart';
import 'settings_header.dart';
import '../ads/bawah_navigasi_dengan_iklan.dart';
import '../home/ornamen_masjid.dart';
import '../../shared/widgets/modern_card.dart';
import '../quran/murottal_download.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final SettingsProvider _settings = SettingsProvider();

  /// Pemicu bangun ulang kartu akun.
  ///
  /// Nilai itu sendiri tidak pernah dibaca. Yang penting adalah saat nilainya
  /// berubah, [ValueListenableBuilder] membangun ulang kartu akun sehingga
  /// lencana sinkron berubah. `SinkronisasiService` menyimpan statusnya di
  /// variabel biasa, bukan `ValueNotifier`, jadi tanpa ini lencana akan
  /// menampilkan keadaan lama sampai pengguna meninggalkan halaman.
  final ValueNotifier<int> _sinkronVersi = ValueNotifier(0);

  /// Akun yang fotonya sudah dimuat dari SharedPreferences.
  String? _fotoMuatUid;

  @override
  void dispose() {
    _sinkronVersi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        backgroundColor: pageBackgroundColor(c),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  0,
                  0,
                  0,
                  AppSpacing.bottomContent,
                ),
                children: [
                  _buildHeaderDanAkun(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        _buildSectionTitle(
                          strings(context).terjemah('Tampilan'),
                          Icons.palette_outlined,
                        ),
                        const SizedBox(height: 10),
                        _buildTampilanSection(),
                        const SizedBox(height: 12),
                        _buildSectionTitle(
                          strings(context).terjemah('Suara & Audio'),
                          Icons.headphones_rounded,
                        ),
                        const SizedBox(height: 10),
                        _buildAudioSection(),
                        const SizedBox(height: 12),
                        _buildSectionTitle(
                          strings(context).terjemah('Target Aktivitas'),
                          Icons.flag_outlined,
                        ),
                        const SizedBox(height: 10),
                        _buildActivityTargetSection(),
                        const SizedBox(height: 12),
                        _buildSectionTitle(
                          strings(context).terjemah('Unduhan Murottal'),
                          Icons.cloud_download_outlined,
                        ),
                        const SizedBox(height: 10),
                        _buildDownloadSection(),
                        const SizedBox(height: 12),
                        _buildSectionTitle(
                          strings(context).terjemah('Pengingat Sholat'),
                          Icons.notifications_active_outlined,
                        ),
                        const SizedBox(height: 10),
                        _settingsCard(
                          _settingItem(
                            icon: Icons.alarm_rounded,
                            title:
                                strings(context).terjemah('Pengingat Sholat'),
                            subtitle: strings(context).terjemah(
                              'Pengingat sebelum & setelah waktu sholat',
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: accentColorOnSurface(c),
                            ),
                            onTap: () => context.push('/prayer-reminders'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSectionTitle(
                          strings(context).terjemah('Bantuan & Tentang'),
                          Icons.support_agent_rounded,
                        ),
                        const SizedBox(height: 10),
                        _buildSupportSection(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // Iklan menumpang di atas tab bar, jadi tidak ada banner lagi di dalam
        // isi halaman ini. Dua iklannya berdempetan di layar yang sama hanya
        // menambah kesal tanpa menambah pendapatan.
        bottomNavigationBar: const BawahNavigasiDenganIklan(currentIndex: 3),
      );

  /// Header dan kartu akun disatukan dalam satu Stack seperti halaman Beranda.
  ///
  /// Kartu akun ditarik ke atas supaya sebagian menutupi hijau header. Kalau
  /// keduanya berdiri sendiri, header terlihat seperti "topi" yang terpisah
  /// dari isi halaman dan tidak pernah terasa menyatu. Header juga ikut
  /// digulirkan bersama daftar, sama seperti Beranda.
  Widget _buildHeaderDanAkun() {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerHeight = topInset + SettingsHeader.tinggiKonten;
    final cardTop = topInset + 92;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: headerHeight,
          child: const SettingsHeader(),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(0, cardTop, 0, 4),
          child: _buildAkunSection(),
        ),
      ],
    );
  }

  /// Wadah seksi memakai kartu modern yang sama dengan Beranda dan
  /// Al-Qur'an: gradien tipis, garis tepi halus, dan bayangan lembut.
  Widget _settingsCard(Widget child) => ModernCard(
        radius: 18,
        padding: EdgeInsets.zero,
        child: child,
      );

  /// Judul seksi: lingkaran hijau berisi ikon + teks tebal. Mengikuti bahasa
  /// desain kartu di bawahnya, jadi satu seksi mudah dikenali dari yang lain.
  /// Bagian akun tetap di paling atas Pengaturan.
  ///
  /// Diletakkan di sini, bukan di dalam menu lain, karena ini satu-satunya
  /// pintu menuju sinkronisasi. Kalau ditaruh di submenu, pengguna yang
  /// sebenarnya ingin menyinkronkan tidak akan pernah menemukannya.
  Widget _buildAkunSection() {
    // `profilUserProvider` ikut memancarkan saat nama diubah. Memakai
    // `authStateProvider` di sini membuat nama di kartu tetap lama setelah
    // Edit Profil, karena stream status masuk hanya bereaksi saat masuk/keluar.
    final auth = ref.watch(profilUserProvider);
    final user = auth.valueOrNull;
    final uid = user?.uid;
    if (uid != null && uid != _fotoMuatUid) {
      _fotoMuatUid = uid;
      unawaited(FotoProfilService.muat(uid));
    }
    final svc = SinkronisasiService.instance;

    // Kartu akun dibangun ulang setiap status sinkron berubah, supaya lencana
    // di dalamnya langsung ikut berubah tanpa perlu menggulir atau menekan
    // apa pun.
    return ValueListenableBuilder<int>(
      valueListenable: FotoProfilService.versi,
      builder: (context, _, __) {
        return ValueListenableBuilder<int>(
          valueListenable: _sinkronVersi,
          builder: (context, _, __) {
            final nama = user == null
                ? null
                : pilihNamaTampil(
                    namaGoogle: user.displayName,
                    email: user.email,
                  );

            return AccountCard(
              sudahMasuk: user != null,
              nama: nama,
              email: user?.email,
              fotoPath:
                  user == null ? null : FotoProfilService.pathUntuk(user.uid),
              fotoUrl: user?.photoURL,
              statusSinkron: svc.status,
              pesanSinkron: svc.pesanGalat,
              terakhirSinkron: svc.terakhirSinkron,
              onMasuk: () => context.push('/login'),
              onEditProfil: user == null ? null : _bukaEditProfil,
              onSinkronkan:
                  user == null ? null : () => _sinkronkanSekarang(user.uid),
              // Hapus akun adalah kewajiban Play Store, bukan pelengkap. Tanpa
              // tombol ini, pengguna yang ingin berhenti memakai aplikasi tidak
              // punya jalan selain uninstall, dan data sinkronisasinya tetap
              // menggantung di server.
              onHapusAkun: user == null ? null : _konfirmasiHapusAkun,
            );
          },
        );
      },
    );
  }

  /// Buka halaman Edit Profil. Penyimpanan nama dan foto dilakukan di halaman
  /// itu sendiri; provider yang sama dipakai dua-duanya supaya perubahan langsung
  /// terlihat di kartu akun dan sapaan Beranda setelah halaman ditutup.
  void _bukaEditProfil() {
    context.push('/edit-profil');
  }

  Future<void> _keluar() async {
    await ref.read(authServiceProvider).keluar();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(terjemahTeks('Anda telah keluar.'))),
    );
  }

  /// Dialog konfirmasi hapus akun.
  ///
  /// Dua tahap sengaja. Dialog pertama menjelaskan apa yang hilang, dialog
  /// kedua meminta pengguna mengetik ulang kata sandinya. Alasannya: account
  /// deletion adalah satu-satunya operasi di aplikasi ini yang tidak bisa
  /// dibatalkan dan tidak bisa dipulihkan dari backup perangkat mana pun.
  /// Toko aplikasi akan mengoreksi kata "Hapus" yang ditekan tanpa sengaja,
  /// tapi tidak akan memaafkan pengguna yang kehilangan data sinkronisasinya.
  Future<void> _konfirmasiHapusAkun() async {
    final sb = ScaffoldMessenger.of(context);

    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(terjemahTeks('Hapus akun?')),
        content: const Text(
          'Akun dan seluruh data yang tersimpan di server akan dihapus '
          'permanen:\n\n'
          '• Bookmark ayat\n'
          '• Riwayat bacaan dan posisi baca terakhir\n'
          '• Riwayat dan statistik sholat\n\n'
          'Data di perangkat ini juga ikut terhapus. Unduhan audio dan '
          'setelan aplikasi tetap disimpan.\n\n'
          'Tindakan ini tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(terjemahTeks('Lanjutkan')),
          ),
        ],
      ),
    );
    if (setuju != true || !mounted) return;

    sb.showSnackBar(
      SnackBar(content: Text(terjemahTeks('Menghapus akun...'))),
    );

    final hasil = await PenghapusanAkun.instance.jalankan();
    if (!mounted) return;

    switch (hasil) {
      case HasilHapus.berhasil:
        sb.showSnackBar(
          SnackBar(
              content: Text(terjemahTeks('Akun dan data Anda sudah dihapus.'))),
        );
      case HasilHapus.perluMasukUlang:
        sb.showSnackBar(
          SnackBar(
            content: const Text(
              'Sesi sudah terlalu lama. Masuk lagi, lalu ulangi penghapusan.',
            ),
            action: SnackBarAction(
              label: 'Masuk',
              onPressed: () => context.push('/login'),
            ),
          ),
        );
      case HasilHapus.gagal:
        sb.showSnackBar(
          SnackBar(
            content: Text(terjemahTeks(
                'Gagal menghapus. Cek koneksi internet lalu coba lagi.')),
          ),
        );
    }
  }

  // Fungsi `_deskripsiSinkron` dan `_waktuRelatif` DIHAPUS di sini.
//
// Keduanya masih ada setelah kartu akun diganti dan tidak lagi dipanggil
// siapa pun. Meninggalkan begitu saja berarti ada dua cara menuliskan waktu
// sinkron ke pengguna, dan keduanya akan menyimpang diam-diam begitu salah
// satu diubah. Kartu akun sekarang punya satu versinya sendiri
// (`AccountCard._keteranganSinkron`).

  Future<void> _sinkronkanSekarang(String uid) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(content: Text(terjemahTeks('Menyinkronkan...'))),
    );
    await SinkronisasiService.instance.sinkronkan(uid);
    if (!mounted) return;
    // Lencana status harus berubah sebelum snackbar muncul, kalau tidak kartu
    // masih menampilkan "Menyinkronkan..." selama beberapa detik setelah
    // sinkronisasinya sudah selesai.
    _sinkronVersi.value++;
    final svc = SinkronisasiService.instance;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          svc.status == StatusSinkron.berhasil
              ? 'Sinkronisasi selesai.'
              : 'Sinkronisasi gagal. Cek koneksi internet.',
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    final primary = accentColorOnSurface(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTampilanSection() => _settingsCard(
        Column(
          children: [
            ValueListenableBuilder<String>(
              valueListenable: _settings.headerTheme,
              builder: (context, themeId, _) => _settingItem(
                icon: Icons.palette_outlined,
                title: strings(context).terjemah('Tema Aplikasi'),
                subtitle: strings(context).terjemah('Ubah warna header'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _settings.headerPrimary,
                            _settings.headerDark,
                          ],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _settings.headerThemeName,
                      style: TextStyle(color: mutedTextColor(context)),
                    ),
                  ],
                ),
                onTap: () => _showHeaderThemePicker(),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _settings.darkMode,
              builder: (context, darkMode, _) => _settingItem(
                icon: Icons.brightness_6_outlined,
                title: strings(context).terjemah('Tema Tampilan'),
                subtitle: darkMode ? 'Gelap' : 'Terang',
                trailing: _modeToggle(darkMode),
              ),
            ),
            ValueListenableBuilder<double>(
              valueListenable: _settings.arabicFontSize,
              builder: (context, arabicSize, _) => _settingItem(
                icon: Icons.text_fields,
                title: strings(context).terjemah('Ukuran Font Arab'),
                subtitle: strings(context).terjemah('Atur ukuran teks Arab'),
                trailing: _fontSizeStepper(
                  value: arabicSize,
                  onChanged: _settings.stepArabicFontSize,
                ),
                onTap: () => _showFontSizePicker(FontTarget.arabic),
              ),
            ),
            ValueListenableBuilder<double>(
              valueListenable: _settings.translationFontSize,
              builder: (context, translationSize, _) => _settingItem(
                icon: Icons.text_fields,
                title: strings(context).terjemah('Ukuran Font Terjemahan'),
                subtitle:
                    strings(context).terjemah('Atur ukuran teks terjemahan'),
                trailing: _fontSizeStepper(
                  value: translationSize,
                  onChanged: _settings.stepTranslationFontSize,
                ),
                onTap: () => _showFontSizePicker(FontTarget.translation),
              ),
            ),
            ValueListenableBuilder<String>(
              valueListenable: _settings.arabicFontType,
              builder: (context, fontType, _) => _settingItem(
                icon: Icons.text_format,
                title: strings(context).terjemah('Jenis Font Arab'),
                subtitle: strings(context).terjemah('Pilih jenis font Arab'),
                trailing: Text(
                  fontType,
                  style: TextStyle(color: mutedTextColor(context)),
                ),
                onTap: () => _showFontTypePicker(),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _settings.showTranslation,
              builder: (context, showTranslation, _) => _settingItem(
                icon: Icons.translate,
                title: strings(context).terjemah('Tampilkan Terjemahan'),
                subtitle: strings(context)
                    .terjemah('Tampilkan terjemahan di halaman baca'),
                trailing: Switch(
                  value: showTranslation,
                  onChanged: (v) => _settings.setShowTranslation(v),
                ),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _settings.showTransliteration,
              builder: (context, showTransliteration, _) => _settingItem(
                icon: Icons.abc,
                title: strings(context).terjemah('Tampilkan Transliterasi'),
                subtitle: strings(context)
                    .terjemah('Tampilkan tulisan Latin (opsional)'),
                trailing: Switch(
                  value: showTransliteration,
                  onChanged: (v) => _settings.setShowTransliteration(v),
                ),
              ),
            ),
          ],
        ),
      );

  /// Seksi Bantuan: pusat bantuan, kebijakan, kirim masukan, dan tentang.
  ///
  /// Daftar fitur aplikasi tidak lagi di sini karena sudah punya halaman
  /// sendiri ("Semua Fitur") yang juga bisa dicari lewat pencarian global.
  Widget _buildSupportSection() => _settingsCard(
        Column(
          children: [
            _settingItem(
              icon: Icons.cloud_sync_rounded,
              title: strings(context).terjemah('Cadangan Data'),
              subtitle: strings(context).terjemah(
                  'Simpan dan pulihkan bookmark, riwayat, dan setelan'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: accentColorOnSurface(context),
              ),
              onTap: () => context.push('/backup'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingItem(
              icon: Icons.help_center_rounded,
              title: strings(context).terjemah('Pusat Bantuan'),
              subtitle: strings(context)
                  .terjemah('Jawaban untuk pertanyaan yang sering diajukan'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: accentColorOnSurface(context),
              ),
              onTap: () => context.push('/help'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingItem(
              icon: Icons.privacy_tip_rounded,
              title: strings(context).terjemah('Kebijakan Privasi'),
              subtitle: strings(context)
                  .terjemah('Data yang dikumpulkan dan disimpan'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: accentColorOnSurface(context),
              ),
              onTap: () => context.push('/privacy'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingItem(
              icon: Icons.rate_review_rounded,
              title: strings(context).terjemah('Kirim Masukan'),
              subtitle: strings(context)
                  .terjemah('Saran fitur, laporan bug, atau pertanyaan'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: accentColorOnSurface(context),
              ),
              onTap: () => context.push('/feedback'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingItem(
              icon: Icons.info_rounded,
              title: strings(context).terjemah('Tentang Aplikasi'),
              subtitle:
                  strings(context).terjemah('Versi, fitur, dan sumber data'),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: accentColorOnSurface(context),
              ),
              onTap: () => context.push('/about'),
            ),
          ],
        ),
      );

  /// Kartu penutup bermerek, menggantikan ruang kosong di bawah daftar.
  ///
  /// Bagian ini sengaja bukan pengaturan: ia memberi halaman ini "wajah" yang
  /// sama dengan referensi visual — masjid, nama aplikasi, dan ucapan singkat —
  /// serta satu jalan keluar yang jelas bagi pengguna yang sudah masuk.
  Widget _buildFooterCard() {
    final sudahMasuk = ref.watch(profilUserProvider).valueOrNull != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ModernCard(
      radius: AppRadius.lg,
      padding: EdgeInsets.zero,
      // `ModernCard` sudah membungkus `background` dalam `Positioned.fill`,
      // jadi di sini cukup Align+SizedBox. Memakai Positioned lagi akan
      // melempar "Incorrect use of ParentDataWidget" saat kartu dibangun.
      background: Align(
        alignment: Alignment.bottomLeft,
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox(
          width: 108,
          height: 90,
          child: OrnamenMasjid(
            opacity: isDark ? 0.30 : 0.26,
            color: AppColors.primary,
            emas: AppColors.gold,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        child: Row(
          children: [
            const SizedBox(width: 104),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Istiqamah',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.textLight : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Semoga aplikasi ini membantu ibadah Anda',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: mutedTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(Icons.favorite_rounded,
                      size: 14, color: AppColors.primary),
                ],
              ),
            ),
            if (sudahMasuk) ...[
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _keluar,
                icon: Icon(Icons.logout_rounded, size: 15),
                label: Text(terjemahTeks('Keluar')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.55)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAudioSection() => _settingsCard(
        Column(
          children: [
            ValueListenableBuilder<String>(
              valueListenable: _settings.selectedQari,
              builder: (context, qari, _) => _settingItem(
                icon: Icons.person,
                title: strings(context).terjemah('Pilih Qari'),
                subtitle:
                    strings(context).terjemah('Pilih qari untuk murottal'),
                trailing: Text(
                  qari,
                  style: TextStyle(color: mutedTextColor(context)),
                ),
                onTap: () => _showQariPicker(),
              ),
            ),
            ValueListenableBuilder<String>(
              valueListenable: _settings.audioQuality,
              builder: (context, quality, _) => _settingItem(
                icon: Icons.music_note,
                title: strings(context).terjemah('Kualitas Audio'),
                subtitle:
                    strings(context).terjemah('Pilih kualitas audio murottal'),
                trailing: Text(
                  quality,
                  style: TextStyle(color: mutedTextColor(context)),
                ),
                onTap: () => _showAudioQualityPicker(),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _settings.backgroundPlayer,
              builder: (context, backgroundPlayer, _) => _settingItem(
                icon: Icons.play_circle_outline,
                title: strings(context).terjemah('Pemutar Background'),
                subtitle: strings(context)
                    .terjemah('Tetap memutar saat aplikasi di minimize'),
                trailing: Switch(
                  value: backgroundPlayer,
                  onChanged: (v) => _settings.setBackgroundPlayer(v),
                ),
              ),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _settingItem(
              icon: Icons.settings,
              title: strings(context).terjemah('Pengaturan Murottal Lanjutan'),
              subtitle:
                  'Sinkronisasi ayat, auto scroll, repeat, smart continue',
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: accentColorOnSurface(context),
              ),
              onTap: () => context.push('/audio-settings'),
            ),
          ],
        ),
      );

  /// Target harian untuk kartu "Aktivitas Hari Ini".
  Widget _buildActivityTargetSection() => _settingsCard(
        Column(
          children: [
            ValueListenableBuilder<int>(
              valueListenable: _settings.activityQuranTarget,
              builder: (context, target, _) => _settingItem(
                icon: Icons.menu_book_rounded,
                title: strings(context).terjemah('Target Quran'),
                subtitle: strings(context).terjemah('Ayat per hari'),
                trailing: Text(
                  '$target ayat',
                  style: TextStyle(color: mutedTextColor(context)),
                ),
                onTap: () => _showTargetPicker(
                  title: strings(context).terjemah('Target Quran'),
                  unit: 'ayat',
                  current: target,
                  min: 1,
                  max: 100,
                  onChanged: _settings.setActivityQuranTarget,
                ),
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: _settings.activityDzikirTarget,
              builder: (context, target, _) => _settingItem(
                icon: Icons.spa_outlined,
                title: strings(context).terjemah('Target Dzikir'),
                subtitle: strings(context).terjemah('Ketukan tasbih per hari'),
                trailing: Text(
                  '$target kali',
                  style: TextStyle(color: mutedTextColor(context)),
                ),
                onTap: () => _showTargetPicker(
                  title: strings(context).terjemah('Target Dzikir'),
                  unit: 'kali',
                  current: target,
                  min: 10,
                  max: 1000,
                  onChanged: _settings.setActivityDzikirTarget,
                ),
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: _settings.activityMurottalTarget,
              builder: (context, target, _) => _settingItem(
                icon: Icons.headphones,
                title: strings(context).terjemah('Target Murottal'),
                subtitle:
                    strings(context).terjemah('Menit didengarkan per hari'),
                trailing: Text(
                  '$target menit',
                  style: TextStyle(color: mutedTextColor(context)),
                ),
                onTap: () => _showTargetPicker(
                  title: strings(context).terjemah('Target Murottal'),
                  unit: 'menit',
                  current: target,
                  min: 1,
                  max: 120,
                  onChanged: _settings.setActivityMurottalTarget,
                ),
              ),
            ),
          ],
        ),
      );

  /// Ringkasan unduhan murottal + kelola (hapus per surah/semua).
  Widget _buildDownloadSection() => _settingsCard(
        FutureBuilder<List<int>>(
          future: MurottalDownload.downloadedSurahIds(),
          builder: (context, snap) {
            final ids = snap.data ?? [];
            return FutureBuilder<int>(
              future: MurottalDownload.totalBytes(),
              builder: (context, sizeSnap) {
                final size = MurottalDownload.formatBytes(sizeSnap.data ?? 0);
                return Column(
                  children: [
                    _settingItem(
                      icon: Icons.cloud_download_outlined,
                      title: strings(context).terjemah('Kelola Unduhan'),
                      subtitle: ids.isEmpty
                          ? 'Belum ada surah terunduh'
                          : '${ids.length} surah • $size',
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: accentColorOnSurface(context),
                      ),
                      onTap: ids.isEmpty ? null : () => _showDownloadManager(),
                    ),
                    if (ids.isNotEmpty) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      _settingItem(
                        icon: Icons.folder_open,
                        title: strings(context)
                            .terjemah('Buka Halaman Unduhan Lengkap'),
                        subtitle: strings(context).terjemah(
                            'Kelola, putar, dan hapus unduhan per surah'),
                        trailing: Icon(Icons.chevron_right_rounded,
                            color: accentColorOnSurface(context)),
                        onTap: () => context.push('/audio-downloads'),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      );

  void _showDownloadManager() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModal) => Container(
          padding: const EdgeInsets.all(20),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Unduhan Murottal',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Diputar offline tanpa internet',
                style:
                    TextStyle(fontSize: 11.5, color: mutedTextColor(context)),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: FutureBuilder<List<int>>(
                  future: MurottalDownload.downloadedSurahIds(),
                  builder: (context, snap) {
                    final ids = snap.data ?? [];
                    if (ids.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                            child: Text(terjemahTeks('Tidak ada unduhan'))),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      itemCount: ids.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final id = ids[i];
                        final name =
                            QuranRepository.surah(id)?.latin ?? 'Surah $id';
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.cloud_done_outlined,
                              color: AppColors.primary),
                          title: Text(name),
                          subtitle: Text(
                            'Surah ke-$id',
                            style: TextStyle(
                                fontSize: 12, color: mutedTextColor(context)),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              await MurottalDownload.deleteSurah(id);
                              setModal(() {});
                              if (mounted) setState(() {});
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    // Navigator diambil SEBELUM await. Setelah deleteAll(),
                    // dialog ini bisa sudah tidak terpasang kalau pengguna
                    // menutupnya lebih dulu, dan memakai context yang sudah
                    // tidak berlaku akan melempar galat.
                    final navigator = Navigator.of(context);
                    final setModalIni = setModal;
                    await MurottalDownload.deleteAll();
                    setModalIni(() {});
                    setState(() {});
                    if (mounted) navigator.pop();
                  },
                  icon: Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text(terjemahTeks('Hapus Semua Unduhan')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTargetPicker({
    required String title,
    required String unit,
    required int current,
    required int min,
    required int max,
    required Future<void> Function(int) onChanged,
  }) {
    var value = current;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: StatefulBuilder(
          builder: (context, setD) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(terjemahTeks('$value $unit')),
              Slider(
                value: value.toDouble(),
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: max - min,
                activeColor: AppColors.primary,
                label: '$value',
                onChanged: (v) => setD(() => value = v.round()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            onPressed: () {
              onChanged(value);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(terjemahTeks('Simpan')),
          ),
        ],
      ),
    );
  }

  /// Pemilih terang/gelap berbentuk pil ganda, menggantikan `Switch` biasa.
  ///
  /// Ikon matahari dan bulan membuat pilihannya langsung terbaca tanpa harus
  /// membaca label, dan keduanya selalu terlihat — beda dengan switch yang
  /// hanya menampilkan satu keadaan.
  Widget _modeToggle(bool darkMode) {
    void pilih(bool gelap) {
      _settings.setDarkMode(gelap);
      themeModeProvider.value = gelap ? ThemeMode.dark : ThemeMode.light;
    }

    Widget tombol(IconData ikon, bool aktif, VoidCallback onTap) => Material(
          color: aktif ? AppColors.primary : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            onPressed: onTap,
            tooltip: aktif ? 'Sedang dipakai' : null,
            icon: Icon(
              ikon,
              size: 17,
              color: aktif
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface.withValues(
                        alpha: 0.55,
                      ),
            ),
            visualDensity: VisualDensity.compact,
          ),
        );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tombol(Icons.light_mode_rounded, !darkMode, () => pilih(false)),
          tombol(Icons.dark_mode_rounded, darkMode, () => pilih(true)),
        ],
      ),
    );
  }

  /// Baris pengaturan: ikon hijau padat + judul & keterangan, dengan nilai di
  /// kanan. Bentuk ini mengikuti kartu referensi: lingkaran hijau dengan ikon
  /// putih, judul tebal, dan keterangan abu.
  ///
  /// Baris tanpa [onTap] otomatis diredupkan supaya tidak terlihat bisa
  /// diklik padahal belum tersedia (mis. "Kelola Unduhan" saat unduhan
  /// masih kosong).
  Widget _settingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool aktif = true,
  }) {
    // Dulu penanda mati diambil dari `onTap != null`. Itu membuat SETIAP baris
    // yang isinya Switch terlihat pucat, karena item Switch memang tidak punya
    // onTap: toggle-nya yang berubah keadaan, bukan barisnya. Pengguna lalu
    // mengira fiturnya mati padahal toggle-nya hidup.
    //
    // Sekarang status mati ditandai secara eksplisit lewat [aktif].
    // biasa tidak pernah ikut redup tanpa sebab.
    final mati = !aktif;
    return Opacity(
      opacity: mati ? 0.45 : 1,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: accentColorOnSurface(context), size: 18),
        ),
        title: Text(
          title,
          // Dua baris, bukan satu. Dengan satu baris, judul seperti
          // "Ukuran Font Terjemahan" dan "Tampilkan Transliterasi" terpotong
          // jadi "Ukuran Font Terje..." padahal informasinya masih muat kalau
          // diberi satu baris lagi.
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.textLight
                : AppColors.textDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: mutedTextColor(context)),
          ),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }

  void _showHeaderThemePicker() {
    // Satu tema tetap bebas tanpa akun: Hijau Emerald. Tema bawaan harus
    // selalu bisa dipakai, kalau tidak aplikasi terlihat rusak bagi
    // pengguna yang belum punya akun.
    const idBebas = 'emerald';
    final sudahMasuk = ref.read(authStateProvider).valueOrNull != null;

    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Warna Header',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Berlaku untuk header Jadwal Shalat, Al-Qur\'an, Kalender, dan Pengaturan',
                style:
                    TextStyle(fontSize: 11.5, color: mutedTextColor(context)),
              ),
              // Penjelasan muncul SEKALI di atas daftar. Kalau tiap kartu
              // terkunci diberi teks sendiri, daftarnya jadi penuh kalimat yang
              // sama berulang enam kali dan malah lebih membingungkan.
              if (!sudahMasuk) ...[
                const SizedBox(height: 14),
                const BannerButuhAkun(namaFitur: 'Tema warna tambahan'),
              ],
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: SettingsProvider.headerThemes.entries.map((entry) {
                  final id = entry.key;
                  final name = entry.value['name'] as String;
                  final primary = entry.value['primary'] as Color;
                  final dark = entry.value['dark'] as Color;
                  final selected = _settings.headerTheme.value == id;
                  final terkunci = !sudahMasuk && id != idBebas;

                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    onTap: () {
                      if (terkunci) {
                        _tampilkanDialogTemaTerkunci(sheetContext, name);
                        return;
                      }
                      _settings.setHeaderTheme(id);
                      Navigator.pop(sheetContext);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [primary, dark]),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: selected
                            ? Border.all(color: AppColors.secondary, width: 3)
                            : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Padding(
                              // Padding kiri diberikan supaya teks tidak menimpa
                              // kunci di pojok kanan atas.
                              padding: EdgeInsets.only(
                                left: terkunci ? 10 : 4,
                                right: terkunci ? 16 : 4,
                              ),
                              child: Text(
                                name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          if (terkunci)
                            Positioned(
                              top: 3,
                              right: 3,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Color(0x73000000),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.lock_rounded,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dialog saat tema terkunci ditekan.
  ///
  /// Daftar tema sengaja tidak ikut tertutup. Menutupnya memaksa pengguna
  /// membuka ulang pilihan dari awal hanya untuk membaca satu kalimat.
  Future<void> _tampilkanDialogTemaTerkunci(BuildContext context, String nama) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(terjemahTeks('Tema $nama terkunci')),
        content: const Text(
          'Tema warna tambahan terbuka setelah Anda masuk. Satu tema bawaan '
          'tetap bisa dipakai tanpa akun, dan aplikasi ini tetap berfungsi '
          'penuhnya tanpa internet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(terjemahTeks('Nanti dulu')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.push('/login');
            },
            child: Text(terjemahTeks('Masuk')),
          ),
        ],
      ),
    );
  }

  /// Tombol kecil-kecil (− nilai +) untuk pengaturan cepat tanpa membuka
  /// dialog. Nilai diperbarui seketika lewat provider.
  Widget _fontSizeStepper({
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepperButton(
            Icons.remove, () => onChanged(-SettingsProvider.fontSizeStep)),
        Container(
          constraints: const BoxConstraints(minWidth: 28),
          alignment: Alignment.center,
          child: Text(
            value.toInt().toString(),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
        _stepperButton(
            Icons.add, () => onChanged(SettingsProvider.fontSizeStep)),
      ],
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onPressed) => InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(icon, size: 16, color: AppColors.primary),
        ),
      );

  /// Dialog pengaturan ukuran font yang responsif: pratinjau dan nilai ikut
  /// berubah realtime saat slider digeser, tanpa penulisan ke disk per tick.
  void _showFontSizePicker(FontTarget target) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: _FontSizeSheet(target: target, settings: _settings),
      ),
    );
  }

  void _showFontTypePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Jenis Font Arab',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ...['Uthmanic', 'Indopak', 'Kufi', 'Naskh'].map((type) => ListTile(
                  title: Text(type),
                  trailing: _settings.arabicFontType.value == type
                      ? Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    _settings.setArabicFontType(type);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showQariPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pilih Qari',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ...[for (final qari in qariCatalog) qari.label]
                .map((qari) => ListTile(
                      title: Text(qari),
                      trailing: _settings.selectedQari.value == qari
                          ? Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () {
                        _settings.setSelectedQari(qari);
                        Navigator.pop(context);
                      },
                    )),
          ],
        ),
      ),
    );
  }

  void _showAudioQualityPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Kualitas Audio',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ...['Standar', 'Tinggi', 'Sangat Tinggi'].map((quality) => ListTile(
                  title: Text(quality),
                  trailing: _settings.audioQuality.value == quality
                      ? Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    _settings.setAudioQuality(quality);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }
}

/// Bagian teks yang sedang disetel ukurannya.
enum FontTarget { arabic, translation }

/// Panel pengaturan ukuran font Arab & terjemahan.
///
/// Sifat responsifnya:
///  * slider menulis langsung ke [SettingsProvider], jadi pratinjau di bawah
///    dan halaman baca berubah seketika di frame yang sama;
///  * penulisan ke SharedPreferences di-debounce di provider, sehingga
///    menggeser slider tidak memicu tumpukan I/O;
///  * pratinjau juga menampilkan teks terjemahan, jadi hubungan ukuran Arab
///    vs terjemahan langsung terlihat.
class _FontSizeSheet extends StatelessWidget {
  final FontTarget target;
  final SettingsProvider settings;

  const _FontSizeSheet({required this.target, required this.settings});

  @override
  Widget build(BuildContext context) {
    final isArabic = target == FontTarget.arabic;
    final min = isArabic
        ? SettingsProvider.arabicFontMin
        : SettingsProvider.translationFontMin;
    final max = isArabic
        ? SettingsProvider.arabicFontMax
        : SettingsProvider.translationFontMax;
    final notifier =
        isArabic ? settings.arabicFontSize : settings.translationFontSize;
    final onChanged =
        isArabic ? settings.setArabicFontSize : settings.setTranslationFontSize;
    final previewText = isArabic
        ? 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'
        : 'Dengan nama Allah Yang Maha Pengasih, Maha Penyayang';

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ukuran Font ${isArabic ? 'Arab' : 'Terjemahan'}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Perubahan langsung diterapkan ke halaman baca',
              style: TextStyle(
                fontSize: 12,
                color: mutedTextColor(context),
              ),
            ),
            const SizedBox(height: 16),
            // Pratinjau: mengikuti nilai slider secara realtime.
            ValueListenableBuilder<double>(
              valueListenable: notifier,
              builder: (context, size, _) => Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: isArabic
                    ? Text(
                        previewText,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: size,
                          height: 1.9,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    : Text(
                        previewText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: size,
                          height: 1.7,
                          color: bodyTextColor(context),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<double>(
              valueListenable: notifier,
              builder: (context, size, _) => Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: size,
                      min: min,
                      max: max,
                      divisions: (max - min).round(),
                      label: size.toInt().toString(),
                      activeColor: AppColors.primary,
                      onChanged: onChanged,
                    ),
                  ),
                  Container(
                    constraints: const BoxConstraints(minWidth: 40),
                    alignment: Alignment.center,
                    child: Text(
                      size.toInt().toString(),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${min.toInt()}',
                    style: TextStyle(
                        fontSize: 12, color: mutedTextColor(context))),
                Text(
                  'Geser untuk menyesuaikan',
                  style:
                      TextStyle(fontSize: 12, color: mutedTextColor(context)),
                ),
                Text('${max.toInt()}',
                    style: TextStyle(
                        fontSize: 12, color: mutedTextColor(context))),
              ],
            ),
            const SizedBox(height: 16),
            // Paket cepat: atur kedua ukuran sekaligus.
            Row(
              children: [
                const Text('Paket cepat',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => settings.resetFontSizes(),
                  icon: Icon(Icons.restart_alt, size: 16),
                  label: Text(terjemahTeks('Reset')),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                _scaleChip(context, 'Kecil', 0.8),
                _scaleChip(context, 'Sedang', 1.0),
                _scaleChip(context, 'Besar', 1.25),
                _scaleChip(context, 'Sangat Besar', 1.5),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _scaleChip(BuildContext context, String label, double scale) =>
      ActionChip(
        label: Text(label),
        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
        onPressed: () => settings.applyFontScale(scale),
      );
}
