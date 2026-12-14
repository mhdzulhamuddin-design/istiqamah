import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/auth/validasi_sandi.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/indikator_sandi.dart';
import '../../shared/widgets/foto_profil.dart';
import '../../shared/widgets/modern_card.dart';
import '../home/bersapaan_pengguna.dart';
import 'account_card.dart';
import 'foto_profil_service.dart';

/// Batas nama profil. Dipakai validator dan field supaya pesannya konsisten.
const int panjangMaksimalNama = 40;

/// Rapikan nama: buang spasi di tepi dan satukan spasi beruntun.
///
/// Kapitalisasi sengaja tidak diubah — pengguna boleh menulis "ibn
/// al-Khattab" sesuai ejaan yang mereka inginkan.
String bersihkanNamaProfil(String mentah) =>
    mentah.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Pesan galat untuk [bersihkanNamaProfil], atau null bila valid.
String? galatNamaProfil(String mentah) {
  final bersih = bersihkanNamaProfil(mentah);
  if (bersih.isEmpty) return 'Nama tidak boleh kosong.';
  if (bersih.length > panjangMaksimalNama) {
    return 'Nama maksimal $panjangMaksimalNama karakter.';
  }
  return null;
}

/// Halaman untuk mengubah nama tampak dan foto profil.
///
/// Nama disimpan di profil FirebaseAuth, foto disimpan lokal di perangkat dan
/// disinkronkan ke Firebase Storage bila sedang online. Keduanya langsung
/// terlihat di sapaan Beranda dan kartu akun karena memakai
/// [profilUserProvider] dan [FotoProfilService.versi].
class EditProfilPage extends ConsumerStatefulWidget {
  const EditProfilPage({super.key});

  @override
  ConsumerState<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends ConsumerState<EditProfilPage> {
  final _formKey = GlobalKey<FormState>();
  final _sandiKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  final _kataSandiSaatIni = TextEditingController();
  final _kataSandiBaru = TextEditingController();
  final _ulangKataSandi = TextEditingController();

  String? _fotoPath;
  String? _fotoSementara;
  bool _hapusFoto = false;
  bool _menyimpan = false;
  bool _memilihFoto = false;
  bool _tampilGantiSandi = false;
  bool _menyimpanSandi = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(profilUserProvider).valueOrNull;
    _nama = TextEditingController(
      text: pilihNamaTampil(
            namaGoogle: user?.displayName,
            email: user?.email,
          ) ??
          '',
    );
    if (user != null) {
      _fotoPath = FotoProfilService.pathUntuk(user.uid);
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _kataSandiSaatIni.dispose();
    _kataSandiBaru.dispose();
    _ulangKataSandi.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto({required bool dariKamera}) async {
    setState(() => _memilihFoto = true);
    final path = await FotoProfilService.pilih(dariKamera: dariKamera);
    if (!mounted) return;
    setState(() {
      _memilihFoto = false;
      if (path != null) {
        _fotoSementara = path;
        _hapusFoto = false;
      }
    });
  }

  Future<void> _simpan() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = ref.read(profilUserProvider).valueOrNull;
    if (user == null) {
      _pesan('Anda belum masuk.');
      return;
    }

    setState(() => _menyimpan = true);
    try {
      await ref.read(authServiceProvider).ubahNama(
            bersihkanNamaProfil(_nama.text),
          );
      if (_hapusFoto) {
        await FotoProfilService.hapus(user.uid);
      } else if (_fotoSementara != null) {
        await FotoProfilService.simpan(user.uid, _fotoSementara!);
      }
      if (!mounted) return;
      _pesan('Profil berhasil disimpan.');
      context.pop();
    } catch (_) {
      if (!mounted) return;
      _pesan('Gagal menyimpan profil. Periksa koneksi Anda.');
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _simpanKataSandi() async {
    if (!(_sandiKey.currentState?.validate() ?? false)) return;
    if (_kataSandiBaru.text != _ulangKataSandi.text) {
      _pesan('Kata sandi baru dan ulangannya tidak sama.');
      return;
    }

    setState(() => _menyimpanSandi = true);
    try {
      await ref.read(authServiceProvider).ubahKataSandi(
            kataSandiSaatIni: _kataSandiSaatIni.text,
            kataSandiBaru: _kataSandiBaru.text,
          );
      if (!mounted) return;
      _kataSandiSaatIni.clear();
      _kataSandiBaru.clear();
      _ulangKataSandi.clear();
      setState(() => _tampilGantiSandi = false);
      _pesan('Kata sandi berhasil diubah.');
    } catch (_) {
      if (!mounted) return;
      _pesan('Gagal mengubah kata sandi. Periksa kata sandi saat ini.');
    } finally {
      if (mounted) setState(() => _menyimpanSandi = false);
    }
  }

  Future<void> _kirimTautanReset() async {
    final email = ref.read(profilUserProvider).valueOrNull?.email;
    if (email == null || email.isEmpty) {
      _pesan('Email akun tidak ditemukan.');
      return;
    }
    try {
      await ref.read(authServiceProvider).kirimTautanResetSandi(email);
      _pesan('Tautan reset sandi dikirim ke $email.');
    } catch (_) {
      _pesan('Gagal mengirim tautan reset. Periksa koneksi Anda.');
    }
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Widget _tombolFoto({
    required String label,
    required IconData icon,
    required VoidCallback? onTap,
  }) =>
      Material(
        color: Colors.white.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _avatar(
    BuildContext context,
    String? email, {
    bool diAtasGradient = false,
  }) {
    final warnaDepan =
        diAtasGradient ? Colors.white : accentColorOnSurface(context);
    final inisial = AccountCard.inisialDari(_nama.text, email);
    final fallback = Container(
      color: diAtasGradient
          ? AppColors.primaryDark
          : Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: inisial != null
          ? Text(
              inisial,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: warnaDepan,
              ),
            )
          : Icon(
              Icons.person_outline_rounded,
              size: 34,
              color: warnaDepan,
            ),
    );

    return ClipOval(
      child: SizedBox(
        width: 96,
        height: 96,
        child: FotoProfil(
          path: _fotoSementara ?? _fotoPath,
          url: _hapusFoto
              ? null
              : ref.read(profilUserProvider).valueOrNull?.photoURL,
          fallback: fallback,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(profilUserProvider).valueOrNull;
    final punyaSandi = ref.watch(authServiceProvider).punyaKataSandi;
    final namaTampil = bersihkanNamaProfil(_nama.text);
    final adaFoto =
        _fotoSementara != null || (!_hapusFoto && _fotoPath != null);

    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      appBar: null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          0,
          16,
          AppSpacing.bottomContent,
        ),
        children: [
          AppPageHeader(
            icon: Icons.person_outline_rounded,
            eyebrow: strings(context).terjemah('Akun'),
            title: strings(context).editProfil,
            subtitle: Text(
              strings(context)
                  .terjemah('Ubah nama dan foto yang tampil di aplikasi.'),
            ),
          ),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: _avatar(
                          context,
                          user?.email,
                          diAtasGradient: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        namaTampil.isEmpty ? 'Profil Anda' : namaTampil,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user?.email ?? '',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _tombolFoto(
                            label: 'Galeri',
                            icon: Icons.photo_library_outlined,
                            onTap: _memilihFoto
                                ? null
                                : () => _pilihFoto(dariKamera: false),
                          ),
                          _tombolFoto(
                            label: 'Kamera',
                            icon: Icons.photo_camera_outlined,
                            onTap: _memilihFoto
                                ? null
                                : () => _pilihFoto(dariKamera: true),
                          ),
                          if (adaFoto)
                            _tombolFoto(
                              label: 'Hapus Foto',
                              icon: Icons.delete_outline_rounded,
                              onTap: () => setState(() => _hapusFoto = true),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'INFORMASI PRIBADI',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: mutedTextColor(context),
                    ),
                  ),
                ),
                ModernCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nama,
                        enabled: !_menyimpan,
                        textInputAction: TextInputAction.done,
                        maxLength: panjangMaksimalNama,
                        onFieldSubmitted: (_) => _simpan(),
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          helperText:
                              'Nama ini tampil di beranda dan kartu akun.',
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 1.4,
                            ),
                          ),
                        ),
                        validator: (nilai) => galatNamaProfil(nilai ?? ''),
                      ),
                      if (namaTampil.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Pratinjau: Assalamu\'alaikum, $namaTampil',
                            style: TextStyle(
                              fontSize: 12,
                              color: accentColorOnSurface(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.26),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    clipBehavior: Clip.antiAlias,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: _menyimpan ? null : _simpan,
                      child: SizedBox(
                        height: 54,
                        child: Center(
                          child: _menyimpan
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.save_rounded,
                                        size: 19, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text(
                                      'Simpan Perubahan',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ModernCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 20,
                        color: accentColorOnSurface(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Keamanan Akun',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Jaga kata sandi Anda tetap aman.',
                            style: TextStyle(fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (punyaSandi) ...[
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _tampilGantiSandi = true),
                    icon: Icon(Icons.key_outlined, size: 18),
                    label: Text(terjemahTeks('Ganti Kata Sandi')),
                    style: OutlinedButton.styleFrom(
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 44),
                    ),
                  ),
                  if (_tampilGantiSandi) ...[
                    const SizedBox(height: 16),
                    Form(
                      key: _sandiKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _kataSandiSaatIni,
                            obscureText: true,
                            enabled: !_menyimpanSandi,
                            decoration: const InputDecoration(
                              labelText: 'Kata sandi saat ini',
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                            ),
                            validator: (v) => (v?.isEmpty ?? true)
                                ? 'Kata sandi saat ini wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _kataSandiBaru,
                            obscureText: true,
                            enabled: !_menyimpanSandi,
                            decoration: const InputDecoration(
                              labelText: 'Kata sandi baru',
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (v) => galatSandiKuat(v ?? ''),
                          ),
                          IndikatorSandi(sandi: _kataSandiBaru.text),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _ulangKataSandi,
                            obscureText: true,
                            enabled: !_menyimpanSandi,
                            decoration: const InputDecoration(
                              labelText: 'Ulangi kata sandi baru',
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                            ),
                            validator: (v) => (v?.isEmpty ?? true)
                                ? 'Ulangi kata sandi baru wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed:
                                _menyimpanSandi ? null : _simpanKataSandi,
                            child: Text(_menyimpanSandi
                                ? 'Menyimpan...'
                                : 'Simpan Kata Sandi'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ] else ...[
                  Text(
                    user?.email == null
                        ? 'Masuk untuk mengelola kata sandi Anda.'
                        : 'Akun ini masuk dengan Google. Kata sandi dikelola '
                            'oleh Google, bukan oleh aplikasi.',
                    style: TextStyle(
                      fontSize: 12,
                      color: mutedTextColor(context),
                      height: 1.4,
                    ),
                  ),
                  if (user?.email != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: OutlinedButton.icon(
                        onPressed: _kirimTautanReset,
                        icon: Icon(Icons.mail_outline_rounded, size: 18),
                        label: Text(terjemahTeks('Kirim Tautan Reset Sandi')),
                        style: OutlinedButton.styleFrom(
                          shape: const StadiumBorder(),
                          minimumSize: const Size(0, 44),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
