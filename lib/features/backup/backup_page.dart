import 'dart:io';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_header.dart';
import '../ads/banner_iklan.dart';
import '../backup/backup_service.dart';

/// Halaman cadangan dan pemulihan data.
///
/// Prinsip yang dipakai di seluruh halaman ini: tidak ada tombol yang
/// menimpa atau menghapus data tanpa konfirmasi yang menyebutkan jumlahnya,
/// dan setiap hasil operasi ditampilkan apa adanya, termasuk kalau sebagian
/// gagal.
class BackupPage extends StatefulWidget {
  const BackupPage({super.key});

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final BackupService _layanan = BackupService();

  bool _sibuk = false;
  String? _pesan;

  List<File> _berkas = [];

  @override
  void initState() {
    super.initState();
    _muatBerkas();
  }

  Future<void> _muatBerkas() async {
    final isi = await _layanan.daftarBerkasBackup();
    if (!mounted) return;
    setState(() => _berkas = isi);
  }

  Future<void> _jalankan(Future<void> Function() aksi) async {
    if (_sibuk) return;
    setState(() {
      _sibuk = true;
      _pesan = null;
    });
    try {
      await aksi();
    } catch (e) {
      if (!mounted) return;
      setState(() => _pesan = 'Gagal: $e');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _ekspor() => _jalankan(() async {
        final file = await _layanan.ekspor();
        await _muatBerkas();
        if (!mounted) return;
        _tampilDialog(
          judul: 'Backup tersimpan',
          isi: 'Berkas ditulis sebagai:\n\n${file.path}\n\nSimpan atau kirim '
              'berkas ini ke tempat lain, misalnya ke email atau penyimpanan '
              'awan. Kalau HP hilang tanpa berkas backup, datanya tidak bisa '
              'dikembalikan.',
        );
      });

  Future<void> _pulihkan(File file) async {
    final data = await BackupService.bacaBerkas(file);
    if (!mounted) return;

    // Berkas milik aplikasi lain bukan urusan halaman ini.
    if (data == null) {
      _tampilPesan('Berkas itu bukan backup Istiqamah.');
      return;
    }

    final jumlah = data['jumlah'];
    final baris = jumlah is Map<String, dynamic>
        ? '${jumlah['bookmark'] ?? 0} bookmark, ${jumlah['sholat'] ?? 0} sholat, '
            '${jumlah['progres'] ?? 0} posisi baca, ${jumlah['riwayat'] ?? 0} riwayat'
        : 'isi tidak terbaca';

    if (!mounted) return;
    final pilihan = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(terjemahTeks('Pulihkan data?')),
        content: Text(
          'Berkas ini berisi:\n$baris\n\n'
          'Ganti: data yang ada sekarang DIHAPUS lalu diisi dari berkas.\n'
          'Gabung: data yang ada dipertahankan, isinya digabungkan.\n\n'
          'Yang tidak bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(terjemahTeks('Batal')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('ganti'),
            child: Text(terjemahTeks('Ganti')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop('gabung'),
            child: Text(terjemahTeks('Gabung')),
          ),
        ],
      ),
    );
    if (pilihan == null) return;

    await _jalankan(() async {
      final hasil = await _layanan.impor(data, ganti: pilihan == 'ganti');
      if (!mounted) return;
      _tampilDialog(
        judul: 'Pemulihan selesai',
        isi: 'Yang berhasil dikembalikan:\n\n$hasil',
      );
    });
  }

  Future<void> _hapusBerkas(File file) async {
    final pilihan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(terjemahTeks('Hapus berkas backup?')),
        content: Text(
          'Berkas ${file.uri.pathSegments.last} akan dihapus dari perangkat. '
          'Data yang sudah ada di aplikasi tidak ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(terjemahTeks('Batal')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(terjemahTeks('Hapus')),
          ),
        ],
      ),
    );
    if (pilihan != true) return;

    await _jalankan(() async {
      await file.delete();
      await _muatBerkas();
      if (mounted) _tampilPesan('Berkas dihapus.');
    });
  }

  Future<void> _bagikan(File file) => _jalankan(() async {
        // Tidak memakai paket berbagi: berkas ada di folder aplikasi yang
        // tidak bisa dibaca aplikasi lain di Android, jadi menyalinnya ke
        // penyimpanan bersama lebih sederhana dan tidak menambah dependensi.
        await file
            .copy('/storage/emulated/0/Download/${file.uri.pathSegments.last}');
        if (!mounted) return;
        _tampilDialog(
          judul: 'Backup disalin',
          isi: 'Berkas juga disalin ke folder Download:\n\n'
              '${file.uri.pathSegments.last}\n\n'
              'Dari sana bisa dikirim lewat email, WhatsApp, atau aplikasi '
              'lain.',
        );
      });

  void _tampilPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  void _tampilDialog({required String judul, required String isi}) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(judul),
        content: SingleChildScrollView(child: Text(isi)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(terjemahTeks('Tutup')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.cloud_sync_rounded,
            title: 'Cadangan Data',
            subtitle: Text(terjemahTeks('Simpan dan pulihkan data Anda')),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                AppSpacing.bottomContent,
              ),
              children: [
                _kartu(
                  context,
                  icon: Icons.umbrella_rounded,
                  judul: 'Sebelum memulai',
                  isi: 'Cadangan hanya berguna kalau berkasnya disimpan di '
                      'luar perangkat. Berkas di dalam aplikasi ikut hilang '
                      'kalau HP rusak, hilang, atau diodeset ulang.\n\n'
                      'Cadangan juga tidak tersinkron otomatis. Kalau HP '
                      'berganti, bring data pulihkan dari berkas secara '
                      'manual.',
                ),
                const SizedBox(height: 14),
                _kartuAksi(
                  context,
                  icon: Icons.save_alt_rounded,
                  judul: 'Buat Cadangan',
                  isi: 'Tulis seluruh data ke berkas di perangkat.',
                  sedang: _sibuk,
                  onTap: _ekspor,
                ),
                const SizedBox(height: 10),
                _kartuAksi(
                  context,
                  icon: Icons.checklist_rounded,
                  judul: 'Isi Cadangan',
                  isi: 'Rincian data yang akan disimpan.',
                  sedang: _sibuk,
                  onTap: () => _jalankan(() async {
                    final r = await _layanan.hitungIsi();
                    if (!mounted) return;
                    _tampilDialog(judul: 'Isi cadangan', isi: '$r');
                  }),
                ),
                if (_pesan != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E5),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      _pesan!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF8A5A00),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                _label(context, 'BERKAS TERSIMPAN'),
                const SizedBox(height: 10),
                if (_berkas.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : scheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.15)),
                    ),
                    child: Text(
                      'Belum ada berkas cadangan.\n\nTekan "Buat Cadangan" '
                      'untuk membuat yang pertama.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: scheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  )
                else
                  for (final f in _berkas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color:
                              isDark ? AppColors.darkSurface : scheme.surface,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(
                              color: scheme.primary.withValues(alpha: 0.15)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.description_rounded,
                                    size: 18, color: scheme.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    f.uri.pathSegments.last,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _ukuran(File(f.path).lengthSync()),
                              style: TextStyle(
                                fontSize: 11.5,
                                color: scheme.onSurface.withValues(alpha: 0.65),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton.icon(
                                  onPressed: _sibuk ? null : () => _pulihkan(f),
                                  icon: Icon(Icons.restore_rounded, size: 17),
                                  label: Text(terjemahTeks('Pulihkan')),
                                ),
                                TextButton.icon(
                                  onPressed: _sibuk ? null : () => _bagikan(f),
                                  icon: Icon(Icons.share_rounded, size: 17),
                                  label: Text(terjemahTeks('Salin')),
                                ),
                                TextButton.icon(
                                  onPressed:
                                      _sibuk ? null : () => _hapusBerkas(f),
                                  icon: Icon(Icons.delete_outline_rounded,
                                      size: 17, color: scheme.error),
                                  label: Text('Hapus',
                                      style: TextStyle(color: scheme.error)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 14),
                _kartu(
                  context,
                  icon: Icons.info_outline_rounded,
                  judul: 'Yang ikut disimpan',
                  isi:
                      'Bookmark, riwayat kehadiran sholat, posisi baca terakhir '
                      'tiap surah, riwayat bacaan, dan setelan seperti tema, '
                      'ukuran font, kualitas audio, serta jadwal pengingat.\n\n'
                      'Yang tidak ikut: cache jadwal sholat, posisi audio '
                      'terakhir, dan penanda adzan yang tertunda. Ketiganya '
                      'dihitung ulang sendiri.',
                ),
                const SizedBox(height: 16),
                // Iklan di akhir halaman cadangan, setelah semua penjelasan.
                const BannerIklan(),
              ],
            ),
          ),
        ],
      ),
      // Hanya ada empat tab di navigasi bawah (0 sampai 3), dan halaman ini
      // dibuka dari Pengaturan yang ada di bawah tab "Lainnya".
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _label(BuildContext context, String teks) => Text(
        teks,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: Theme.of(context).colorScheme.primary,
        ),
      );

  Widget _kartu(
    BuildContext context, {
    required IconData icon,
    required String judul,
    required String isi,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isi,
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: scheme.onSurface.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuAksi(
    BuildContext context, {
    required IconData icon,
    required String judul,
    required String isi,
    required bool sedang,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: sedang ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: sedang
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: scheme.primary,
                      ),
                    )
                  : Icon(icon, color: scheme.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isi,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: scheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _ukuran(int byte) {
    if (byte < 1024) return '$byte B';
    if (byte < 1024 * 1024) return '${(byte / 1024).toStringAsFixed(1)} KB';
    return '${(byte / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
