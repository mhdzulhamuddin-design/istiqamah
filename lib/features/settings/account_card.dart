import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/sync/sinkronisasi_service.dart';
import '../../shared/widgets/foto_profil.dart';
import '../../shared/widgets/modern_card.dart';
import '../home/bersapaan_pengguna.dart';

/// Kartu akun untuk halaman Pengaturan.
///
/// Dipisah dari halaman karena isinya berbeda sifatnya dari baris pengaturan
/// biasa. Baris pengaturan lain menjelaskan satu sakelar; kartu ini
/// menampilkan identitas orang yang sedang masuk, lalu tiga tindakan yang
/// bobotnya tidak sama: mengubah nama (aman, sering), menyinkronkan (aman,
/// sering), dan menghapus akun (tidak bisa dibatalkan). "Keluar" sengaja
/// dipindah ke kartu penutup halaman Pengaturan, supaya kartu ini fokus pada
/// identitas dan data akun.
///
/// Semuanya diletakkan dalam satu daftar datar seperti sebelumnya akan
/// menghilangkan perbedaan itu. "Sinkronkan" dan "Hapus Akun" akan terlihat
/// sama pentingnya, padahal yang kedua menghapus data secara permanen.
///
/// Dua masalah nyata yang diperbaiki di sini:
///
///  * **Surel terpotong di tengah kata.** Surel sepanjang
///    `appistiqamah@gmail.com` tidak muat satu baris di ruang yang tersedia,
///    dan sebagai judul `ListTile` ia terpotong jadi `appistiqamah@gmail.co`
///    lalu `m` di baris berikutnya. Itu terbaca seperti galat, bukan seperti
///    alamat akun. Di sini surel memakai [FittedBox] pada satu baris, jadi
///    menyusut sedikit alih-alih terbelah.
///  * **Tidak ada nama.** Kartu ini menampilkan nama yang sudah dihitung
///    oleh `pilihNamaTampil`, sama seperti yang dipakai di sapaan beranda, jadi
///    pengguna tidak perlu membaca surel untuk tahu akunnya siapa.
class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.sudahMasuk,
    this.nama,
    this.email,
    this.fotoPath,
    this.fotoUrl,
    this.statusSinkron = StatusSinkron.belum,
    this.pesanSinkron,
    this.terakhirSinkron,
    this.onMasuk,
    this.onEditProfil,
    this.onSinkronkan,
    this.onHapusAkun,
  });

  final bool sudahMasuk;

  /// Nama yang sudah rapi, hasil dari `pilihNamaTampil`.
  final String? nama;

  final String? email;

  /// Foto lokal hasil Edit Profil, didahulukan atas [fotoUrl].
  final String? fotoPath;

  /// Foto dari profil Firebase (mis. akun Google).
  final String? fotoUrl;

  final StatusSinkron statusSinkron;

  /// Alasan kegagalan sinkron terakhir, kalau ada.
  ///
  /// Sengaja TIDAK ditampilkan ke pengguna.
  ///
  /// Nilainya berisi `e.toString()` dari galat Firebase, jadi bentuknya seperti
  /// `FirebaseException [permission-denied]: Missing or insufficient
  /// permissions.` Itu kode internal, bukan bahasa orang. Lencana merah sudah
  /// memberi tahu ada yang salah, dan `SinkronisasiService` sudah mencatat
  /// pesan mentahnya lewat `debugPrint` untuk menelusuri masalahnya.
  ///
  /// Parameternya tetap ada supaya pemanggil tidak lured untuk mengirim pesan
  /// teknis ke sini, dan supaya ada tempat yang jelas kalau nanti memang perlu
  /// menampilkan alasan yang sudah diterjemahkan.
  final String? pesanSinkron;

  /// Kapan sinkron terakhir berhasil.
  final DateTime? terakhirSinkron;

  final VoidCallback? onMasuk;
  final VoidCallback? onEditProfil;
  final VoidCallback? onSinkronkan;
  final VoidCallback? onHapusAkun;

  /// Diameter avatar. Sedikit lebih besar dari ikon beranda supaya identitas
  /// orang menjadi fokus utama kartu profil.
  static const double avatarSize = 60;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      radius: 20,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: sudahMasuk ? _buildMasuk(context) : _buildBelumMasuk(context),
    );
  }

  // ---------- belum masuk ----------

  Widget _buildBelumMasuk(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(context, inisial: null, tampilIkon: true),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Text(
                    strings(context).terjemah('Belum masuk'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Bookmark, riwayat baca, dan statistik sholat bisa '
                    'diikuti di semua perangkat.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: mutedTextColor(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.icon(
          onPressed: onMasuk,
          icon: const Icon(Icons.login_rounded, size: 18),
          label: Text(strings(context).terjemah('Masuk atau Daftar')),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ],
    );
  }

  // ---------- sudah masuk ----------

  Widget _buildMasuk(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onEditProfil,
              child: _avatar(context,
                  inisial: _inisial, tampilIkon: false, tampilEdit: true),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  GestureDetector(
                    onTap: onEditProfil,
                    child: Text(
                      nama ?? email ?? strings(context).terjemah('Akun Anda'),
                      // Dua baris, bukan satu. Nama orang seperti
                      // "Muhammad Zulhamuddin Uddin" tidak muat satu baris, dan
                      // nama adalah hal yang paling ingin dibaca pengguna di
                      // kartu ini. Memotongnya jadi ellipsis membuat kartu ini
                      // gagal menjalankan fungsinya.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  _surel(context),
                  const SizedBox(height: AppSpacing.sm),
                  _lencanaSinkron(context),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _garis(context),
        // Aksi cukup berupa tombol ikon. Teks panjang membuat kartu akun
        // terasa seperti daftar pengaturan; tooltip tetap memberi arti saat
        // tombol ditekan lama, dan `Semantics` menjaga aksesibilitas.
        Row(
          children: [
            _aksiIkon(
              context,
              ikon: Icons.edit_outlined,
              tooltip: strings(context).terjemah('Edit profil'),
              onTap: onEditProfil,
            ),
            const SizedBox(width: AppSpacing.sm),
            _aksiIkon(
              context,
              ikon: Icons.sync_rounded,
              tooltip: 'Sinkronkan sekarang',
              onTap:
                  statusSinkron == StatusSinkron.berjalan ? null : onSinkronkan,
              sedangBerjalan: statusSinkron == StatusSinkron.berjalan,
            ),
            const SizedBox(width: AppSpacing.sm),
            _aksiIkon(
              context,
              ikon: Icons.delete_outline_rounded,
              tooltip: 'Hapus akun',
              onTap: onHapusAkun,
              bahaya: true,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                _keteranganSinkron(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 11,
                  color: mutedTextColor(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------- bagian-bagian ----------

  /// Huruf untuk avatar, atau null kalau nama dan surel kosong.
  ///
  /// Dipisah dari `build` supaya bisa diuji tanpa merender kartu.
  ///
  /// Dua aturan di sini datang dari kesalahan nyata yang ketahuan lewat tes:
  ///
  ///  * **Nama kosong harus jatuh ke surel.** `nama ?? email` menganggap nama
  ///    berisi spasi saja sebagai nama yang sah, sehingga avatar menampilkan
  ///    ikon orang padahal surelnya masih bisa dipakai.
  ///  * **Surel tidak boleh dipecah jadi dua kata.** `appistiqamah@gmail.com`
  ///    memuat titik, dan memecah di titik menghasilkan inisial "AC" yang
  ///    diambil dari domain, bukan dari nama orang. Untuk surel hanya bagian
  ///    sebelum '@' yang dipakai, dan hanya huruf pertamanya.
  static String? inisialDari(String? nama, String? email) {
    final namaBersih = nama?.trim();
    if (namaBersih != null && namaBersih.isNotEmpty) {
      return _hurufDariNama(namaBersih);
    }

    final surel = email?.trim();
    if (surel == null || surel.isEmpty) return null;
    final lokal = surel.split('@').first;
    if (lokal.isEmpty) return null;
    return lokal.characters.first.toUpperCase();
  }

  /// Huruf awal dari nama.
  ///
  /// Memakai [kataDariNama] supaya pemecahannya sama dengan sapaan di
  /// beranda. Sebelumnya kedua tempat memakai daftar pemisah yang sedikit
  /// berbeda, dan nama bergaya "Muhammad2" berakhir dengan dua hasil yang
  /// berbeda di dua tempat.
  static String? _hurufDariNama(String nama) {
    final kata = kataDariNama(nama);
    if (kata.isEmpty) return null;

    if (kata.length == 1) {
      return kata.first.characters.first.toUpperCase();
    }
    // Dua kata: huruf awal masing-masing, mis. "Zulhamuddin Uddin" jadi "ZU".
    // Maksimal dua huruf, karena tiga huruf mulai terbaca seperti singkatan.
    final a = kata.first.characters.first;
    final b = kata[1].characters.first;
    return (a + b).toUpperCase();
  }

  String? get _inisial => inisialDari(nama, email);

  Widget _avatar(
    BuildContext context, {
    required String? inisial,
    required bool tampilIkon,
    bool tampilEdit = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.24),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: FotoProfil(
            path: fotoPath,
            url: fotoUrl,
            fallback: inisial != null
                ? Text(
                    inisial,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: avatarSize * 0.46,
                  ),
          ),
        ),
        if (tampilEdit && onEditProfil != null)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              child: Icon(
                Icons.edit_rounded,
                size: 12,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }

  /// Ukuran font surel dalam kondisi normal.
  static const double _fontSizeSurel = 13;

  /// Batas bawah penskalaan surel.
  ///
  /// Tanpa batas bawah, surel yang sangat panjang akan menyusut terus sampai
  /// tidak terbaca. Itu sama buruknya dengan terbelah di tengah kata.
  static const double skalaMinimum = 0.85;

  /// Surel dalam satu baris yang menyusut seperlunya, tapi tidak sampai
  /// mikroskopis.
  ///
  /// Dua kegagalan yang harus dihindari:
  ///
  ///  * **Terbelah.** Surel `appistiqamah@gmail.com` sebagai judul `ListTile`
  ///    pernah terpotong jadi `appistiqamah@gmail.co` lalu `m`, yang terlihat
  ///    seperti galat dan tidak bisa disalin.
  ///  * **Susut tanpa batas.** `FittedBox` dengan `scaleDown` tidak punya
  ///    batas bawah, jadi alamat yang sangat panjang menyusut terus sampai
  ///    tidak terbaca.
  ///
  /// Jadi ukuran fontnya dihitung sendiri: dikecilkan sampai [skalaMinimum],
  /// lalu memakai ellipsis kalau memang masih tidak muat. Ellipsis di sini
  /// berarti surelnya tidak mungkin ditampilkan utuh di ruang yang tersedia,
  /// bukan karena ruangnya sempit saja.
  Widget _surel(BuildContext context) {
    final alamat = email?.trim();
    if (alamat == null || alamat.isEmpty) {
      return Text(
        'Akun tanpa email',
        style: TextStyle(
          fontSize: _fontSizeSurel,
          fontStyle: FontStyle.italic,
          color: mutedTextColor(context),
        ),
      );
    }

    final gaya = TextStyle(
      fontSize: _fontSizeSurel,
      color: mutedTextColor(context),
    );

    return LayoutBuilder(
      builder: (context, batasan) {
        // Lebar surel diukur sekali, lalu font-nya diskalakan sebesar
        // perbedaan antara lebar itu dan ruang yang tersedia.
        final pengukur = TextPainter(
          text: TextSpan(text: alamat, style: gaya),
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout();

        final skala = batasan.maxWidth.isFinite && pengukur.width > 0
            ? (pengukur.width / batasan.maxWidth).clamp(skalaMinimum, 1.0)
            : 1.0;

        return Text(
          alamat,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gaya.copyWith(fontSize: _fontSizeSurel * skala),
        );
      },
    );
  }

  /// Lencana kecil yang menunjukkan status sinkron terakhir.
  ///
  /// Dulu informasinya tersembunyi di subtitle baris "Sinkronkan sekarang",
  /// jadi pengguna harus menekan baris itu untuk tahu apakah sinkronnya
  /// sudah berjalan. Lencana membuatnya terlihat tanpa perlu ditekan.
  Widget _lencanaSinkron(BuildContext context) {
    final primary = accentColorOnSurface(context);
    final (ikon, warna, teks) = switch (statusSinkron) {
      StatusSinkron.berjalan => (
          Icons.sync_rounded,
          primary,
          'Menyinkronkan...'
        ),
      StatusSinkron.berhasil => (
          Icons.cloud_done_rounded,
          primary,
          'Tersinkron'
        ),
      StatusSinkron.gagal => (
          Icons.cloud_off_rounded,
          Theme.of(context).colorScheme.error,
          'Sinkronisasi gagal'
        ),
      StatusSinkron.belum => (
          Icons.cloud_queue_rounded,
          mutedTextColor(context),
          'Belum disinkronkan'
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 12, color: warna),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              teks,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: warna,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Keterangan kapan sinkron terakhir berhasil, dalam bahasa pengguna.
  ///
  /// Menghitung selisih waktu sekali saja lalu memakainya berkali-kali,
  /// supaya teks yang tampil tidak berbeda antarbaris hanya karena penghitung
  /// berjalan di antara pemanggilan.
  String _keteranganSinkron() {
    final t = terakhirSinkron;
    if (t == null) return 'Belum pernah disinkronkan';

    final selisih = DateTime.now().difference(t);
    if (selisih.inMinutes < 1) return 'Baru saja disinkronkan';
    if (selisih.inHours < 1) {
      return 'Disinkronkan ${selisih.inMinutes} menit lalu';
    }
    if (selisih.inDays < 1) {
      return 'Disinkronkan ${selisih.inHours} jam lalu';
    }
    return 'Disinkronkan ${selisih.inDays} hari lalu';
  }

  Widget _garis(BuildContext context) => Divider(
        height: 1,
        color:
            Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
      );

  /// Tombol aksi bulat tanpa label. Tooltip dipakai untuk keterangan singkat,
  /// jadi kartu tetap bersih tetapi tombol tetap bisa dipahami.
  Widget _aksiIkon(
    BuildContext context, {
    required IconData ikon,
    required String tooltip,
    required VoidCallback? onTap,
    bool bahaya = false,
    bool sedangBerjalan = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final warna = bahaya ? scheme.error : AppColors.primary;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        enabled: onTap != null,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Opacity(
              opacity: onTap == null ? 0.45 : 1,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: bahaya
                      ? null
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                  color: bahaya ? warna : null,
                ),
                child: sedangBerjalan
                    ? const Padding(
                        padding: EdgeInsets.all(11),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(ikon, size: 20, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
