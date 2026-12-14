import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import 'auth_providers.dart';

/// Nama fitur dalam bahasa pengguna, untuk pesan pada dialog.
const Map<String, String> kNamaFitur = <String, String>{
  'bookmark': 'Bookmark',
  'riwayat-baca': 'Riwayat Bacaan',
  'riwayat-sholat': 'Riwayat Sholat',
  'statistik-sholat': 'Statistik Sholat',
};

/// Daftar fitur yang penulisan datanya ditahan sampai pengguna masuk.
///
/// Yang dikunci HANYA aksi yang pengguna sengaja menekan untuk MENYIMPAN atau
/// MENGUBAH data. Daftar ini sengaja sempit, karena ada dua jenis penulisan
/// yang tidak boleh disentuh:
///
///  * **Penulisan otomatis.** Riwayat baca dan posisi baca ditulis sendiri
///    setiap kali ayat dibuka, dan riwayat sholat ikut terisi setiap kali
///    adzan selesai diputar. Menahannya membuat aplikasi berhenti bekerja
///    tanpa penjelasan: pengguna membaca Al-Qur'an dan menandai sholat, tapi
///    datanya tidak bertambah, dan tidak ada tombol yang bisa diklik untuk
///    memperbaikinya.
///  * **Pembacaan.** Daftar bookmark, riwayat, dan statistik tetap bisa
///    dilihat tanpa akun. Datanya lokal dan tidak butuh server, dan memaksa
///    login hanya untuk melihat daftar akan terasa seperti aplikasi yang
///    menahan fungsi berguna di balik pendaftaran.
///
/// Yang tersisa di sini: aksi eksplisit yang menulis, yaitu menandai atau
/// menghapus bookmark, serta menandai dan membatalkan sholat.
const Set<String> kFiturButuhAkun = <String>{
  'bookmark',
  'riwayat-sholat',
};

/// Pintu untuk menahan penulisan data pribadi di balik akun.
///
/// Pemakaiannya sengaja satu pintu: setiap aksi yang menulis memanggil
/// [Writer.jalankan] lebih dulu. Kalau pemanggilannya mengembalikan false,
/// aksi dibatalkan dan pengguna diberi tahu lewat dialog.
///
/// Keuntungannya:
///  * aturannya ada di satu file, bukan tersebar di tiap tombol
///  * tombol yang baru ditulis belakangan tetap tidak bisa lupa memanggilnya
///  * aturan ini bisa diuji tanpa membangun seluruh halaman
///
/// Aksi hanya dijalankan kalau pengguna sudah masuk, jadi tidak ada kode
/// yang menulis ke lokasi yang salah.
class Writer {
  const Writer(this.ref);

  final WidgetRef ref;

  bool get _sudahMasuk => ref.read(authStateProvider).valueOrNull != null;

  /// Menjalankan [aksi] hanya kalau pengguna sudah masuk.
  ///
  /// Mengembalikan true kalau aksi dijalankan. Kalau tidak, dialog sudah
  /// ditampilkan dan pemanggil tidak perlu melakukan apa-apa lagi.
  Future<bool> jalankan(
    BuildContext context,
    Future<void> Function() aksi, {
    required String fitur,
  }) async {
    if (_sudahMasuk) {
      await aksi();
      return true;
    }
    await _tampilkanDialogMasuk(context, fitur);
    return false;
  }

  /// Versi sinkron untuk aksi yang tidak perlu menunggu.
  bool jalankanSinkron(
    BuildContext context,
    VoidCallback aksi, {
    required String fitur,
  }) {
    if (_sudahMasuk) {
      aksi();
      return true;
    }
    // Dialog tidak ditunggu. Aksi sudah dipastikan tidak berjalan, jadi tidak
    // perlu menunggu sebelum penanda dipanggil.
    _tampilkanDialogMasuk(context, fitur);
    return false;
  }
}

/// Dialog yang menjelaskan kenapa aksi ditolak lalu mengarahkan ke masuk.
///
/// Daftar fitur yang terkunci sengaja tidak disebut. Daftar itu berubah
/// seiring fitur baru ditambahkan, dan menyebut daftar yang sudah tidak
/// lengkap lebih membingungkan daripada tidak menyebut apa pun.
Future<void> _tampilkanDialogMasuk(BuildContext context, String fitur) {
  final nama = kNamaFitur[fitur] ?? fitur;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(terjemahTeks('Masuk dulu')),
      content: Text(
        '$nama disimpan di akun Anda agar bisa diikuti di semua perangkat. '
        'Masuk dulu. Tanpa internet pun aplikasi ini tetap bisa dipakai.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(terjemahTeks('Nanti dulu')),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            // push, bukan go: pengguna mungkin sedang menunda, dan go akan
            // membuang halaman yang sedang dibuka.
            context.push('/login');
          },
          child: Text(terjemahTeks('Masuk')),
        ),
      ],
    ),
  );
}

/// Banner tipis di bagian atas halaman terkunci.
///
/// Halaman yang datanya masih bisa dibaca perlu penjelasan kenapa tombolnya
/// tidak bekerja. Tanpa banner, tombol yang diam-diam tidak dipakai membuat
/// pengguna mengira aplikasinya rusak.
class BannerButuhAkun extends StatelessWidget {
  const BannerButuhAkun({
    super.key,
    required this.namaFitur,
  });

  final String namaFitur;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final teks = scheme.onSecondaryContainer;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.secondary.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_rounded, size: 20, color: teks),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$namaFitur belum aktif',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: teks,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Daftar di bawah tetap bisa dilihat. Masuk dulu untuk '
                  'menyimpan perubahan.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: teks.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: () => context.push('/login'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: Size(0, 36),
            ),
            child: Text(terjemahTeks('Masuk')),
          ),
        ],
      ),
    );
  }
}
