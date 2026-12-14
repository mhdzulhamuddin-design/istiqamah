import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../core/app_version.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/quran_logo.dart';
import '../ads/banner_iklan.dart';

/// Email tujuan masukan. Ganti bila aplikasi sudah punya alamat resmi.
const String kFeedbackEmail = 'appistiqamah@gmail.com';

/// Scaffold bersama untuk halaman bantuan: header gradien + isi yang bisa
/// digulir. Dipakai oleh Pusat Bantuan, Kebijakan, dan Tentang Aplikasi agar
/// ketiganya tampil konsisten tanpa mengulang struktur yang sama.
class SupportScaffold extends StatelessWidget {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  const SupportScaffold({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(
          children: [
            AppPageHeader(
              icon: icon,
              eyebrow: eyebrow,
              title: title,
              subtitle: subtitle == null ? null : Text(subtitle!),
            ),
            Expanded(
              child: ListView(
                // Padding eksplisit menggantikan inset otomatis ListView,
                // jadi tinggi tombol navigasi sistem (back/home/recent)
                // ditambahkan manual. Tanpa ini, tombol terakhir di halaman
                // (mis. "Kirim Lewat Email") tertutup tombol sistem.
                padding: EdgeInsets.fromLTRB(
                  16,
                  18,
                  16,
                  AppSpacing.bottomContentWithSafeArea(context),
                ),
                children: children,
              ),
            ),
          ],
        ),
      );
}

/// Kartu memuat satu blok teks: judul, beberapa paragraf, dan daftar poin.
///
/// Isinya sengaja berupa [String] (bukan Widget) supaya pemanggil tidak
/// perlu mengulang gaya teks di setiap halaman.
class _InfoCard extends StatelessWidget {
  final String title;
  final List<String> paragraphs;
  final List<String> bullets;

  const _InfoCard({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
  });

  @override
  Widget build(BuildContext context) {
    final muted = mutedTextColor(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          for (final p in paragraphs) ...[
            const SizedBox(height: 10),
            Text(
              p,
              style: TextStyle(fontSize: 13, height: 1.55, color: muted),
            ),
          ],
          for (final b in bullets) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    b,
                    style: TextStyle(fontSize: 13, height: 1.5, color: muted),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pusat Bantuan
// ---------------------------------------------------------------------------

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  static const _faqs = <(String, String)>[
    (
      'Bagaimana cara mengubah ukuran teks Arab?',
      'Buka tab Lainnya lalu Pengaturan, bagian Tampilan. Di sana ada baris '
          '"Ukuran Font Arab" dan "Ukuran Font Terjemahan". Tap untuk membuka '
          'slider, atau pakai tombol minus dan plus untuk menyesuaikan '
          'satu per satu. Perubahan langsung diterapkan ke halaman baca.'
    ),
    (
      'Bagaimana cara mendengarkan murottal?',
      'Buka Al-Qur\'an, pilih surah, lalu tekan tombol putar di bagian atas '
          'halaman atau di samping nomor ayat. Pemutar akan muncul di bawah '
          'layar dan bisa dikontrol dari mana saja.'
    ),
    (
      'Bagaimana cara mengunduh murottal untuk offline?',
      'Di halaman baca surah, tekan ikon unduh di pojok kanan atas. Unduhan '
          'disimpan di perangkat dan bisa diputar tanpa internet. Kelola '
          'semua unduhan lewat Pengaturan lalu Unduhan Murottal.'
    ),
    (
      'Bagaimana cara menandai ayat?',
      'Di halaman baca, tekan ikon bookmark di samping nomor ayat. Ayat yang '
          'sudah ditandai bisa dilihat lagi lewat menu Bookmark.'
    ),
    (
      'Kenapa jadwal shalat berbeda dengan masjid saya?',
      'Jadwal dihitung dari koordinat kota yang dipilih. Untuk menyesuaikan, '
          'buka Pengaturan lalu Ubah Lokasi, atau tekan tombol pengaturan di '
          'halaman Jadwal Shalat. Beberapa masjid memakai perhitungan '
          'metode berbeda, jadi selisih beberapa menit adalah wajar.'
    ),
    (
      'Kenapa murottal tidak berbunyi?',
      'Pastikan volume perangkat tidak dalam keadaan bisu, dan tidak ada '
          'aplikasi lain yang sedang memutar suara. Unduhan yang belum selesai '
          'juga tidak bisa diputar.'
    ),
    (
      'Apakah data saya tersimpan di server?',
      'Tidak. Semua catatan seperti bookmark, riwayat shalat, dan target '
          'ibadah disimpan langsung di perangkat dan tidak dikirim ke mana '
          'pun. Lihat halaman Kebijakan untuk rinciannya.'
    ),
    (
      'Bagaimana cara memberi masukan?',
      'Buka Pengaturan lalu Kirim Masukan. Tulis saran atau laporan, lalu '
          'kirim lewat email. Setiap masukan sangat membantu.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final muted = mutedTextColor(context);
    return SupportScaffold(
      icon: Icons.help_center_rounded,
      eyebrow: strings(context).terjemah('Bantuan'),
      title: strings(context).terjemah('Pusat Bantuan'),
      subtitle: strings(context)
          .terjemah('Jawaban untuk pertanyaan yang sering diajukan'),
      children: [
        for (final (question, answer) in _faqs)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FaqTile(question: question, answer: answer, muted: muted),
          ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            'Belum menemukan jawabannya?',
            style: TextStyle(fontSize: 13, color: muted),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/feedback'),
            icon: Icon(Icons.mail_outline_rounded, size: 18),
            label: Text(terjemahTeks('Kirim Masukan')),
          ),
        ),
        const SizedBox(height: 16),
        // Iklan di akhir Pusat Bantuan, setelah daftar pertanyaan.
        const BannerIklan(),
      ],
    );
  }
}

/// Satu pertanyaan yang bisa dibuka-tutup.
class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;
  final Color muted;

  const _FaqTile({
    required this.question,
    required this.answer,
    required this.muted,
  });

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: () => setState(() => _open = !_open),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: primary,
                    ),
                  ),
                ],
              ),
              if (_open) ...[
                const SizedBox(height: 10),
                Text(
                  widget.answer,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.55,
                    color: widget.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kebijakan Privasi
// ---------------------------------------------------------------------------

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SupportScaffold(
      icon: Icons.privacy_tip_rounded,
      eyebrow: strings(context).terjemah('Legal'),
      title: strings(context).terjemah('Kebijakan Privasi'),
      subtitle: strings(context)
          .terjemah('Terakhir diperbarui: versi ${AppVersion.nama}'),
      children: [
        _InfoCard(
          title: strings(context).terjemah('Ringkasan'),
          paragraphs: const [
            'Aplikasi ini tetap berfungsi penuh tanpa akun dan tanpa internet '
                'untuk membaca Al-Qur'
                'an, jadwal shalat, doa, dzikir, dan '
                'Adzan.',
            'Kami tidak melacak perilaku Anda dan tidak menggunakan analitik '
                'pihak ketiga.',
            'Iklan banner dari Google AdMob tampil di bagian bawah beberapa '
                'halaman. Iklan tidak pernah memblokir isi aplikasi.',
            'Ada juga iklan pembuka yang muncul setiap kali aplikasi '
                'dibuka, sebelum layar splash aplikasi.',
            'Bila Anda memilih masuk, data check-in dan bintang Anda '
                'disimpan di akun Firebase, bukan di perangkat. Tanpa akun, '
                'jumlah bintang selalu 0.',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Akun dan sinkronisasi'),
          paragraphs: const [
            'Akun bersifat opsional. Yang dikirim ke sisi server hanya bila '
                'Anda masuk:',
          ],
          bullets: const [
            'Alamat surel, untuk mengenali akun dan mengirim tautan reset sandi',
            'Nama profil dari akun Google, hanya untuk menyapa Anda di beranda',
            'Foto dari akun Google, hanya ditampilkan bila tersedia',
            'Tanggal check-in dan jumlah bintang (tersimpan di akun Firebase)',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Data yang disimpan di perangkat'),
          paragraphs: const [
            'Data berikut ada di perangkat Anda dan tidak dikirim ke server:',
          ],
          bullets: const [
            'Ayat yang Anda tandai sebagai bookmark',
            'Tandaan kehadiran shalat dan riwayatnya',
            'Posisi baca terakhir, riwayat bacaan, dan durasi membaca',
            'Target bacaan, dzikir, dan dengarkan harian',
            'Kota yang dipilih untuk jadwal shalat dan kiblat',
            'Pengaturan tampilan, ukuran font, dan tema',
            'Daftar doa dan data Al-Qur' 'an yang terunduh',
            'Foto profil yang Anda pilih dari galeri atau kamera (hanya lokal)',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Data yang dikirim ke internet'),
          paragraphs: const [
            'Aplikasi ini membutuhkan koneksi internet untuk beberapa hal, dan '
                'hanya mengirim permintaan yang diperlukan untuk itu saja:',
          ],
          bullets: const [
            'Permintaan jadwal shalat untuk koordinat kota yang dipilih',
            'Daftar doa online dari sumber publik',
            'Berkas audio murottal saat diputar atau diunduh',
            'Video kajian dari layanan pihak ketiga saat Anda memutarnya',
            'Check-in dan bintang ke Firebase, hanya bila Anda masuk',
            'Permintaan iklan dari Google AdMob',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Lokasi dan Kota'),
          paragraphs: const [
            'Aplikasi tidak menggunakan GPS dan tidak meminta izin lokasi. '
                'Anda memilih kota dari daftar yang sudah disertakan; '
                'koordinat kota itulah yang dipakai untuk jadwal shalat dan '
                'arah kiblat.',
            'Koordinat kota yang dipilih dikirim ke layanan Aladhan untuk '
                'menghitung waktu shalat. Data itu dipakai saat permintaan '
                'berlangsung dan tidak disimpan di server kami.',
            'Anda bisa mengganti kota kapan saja lewat Pengaturan lalu Ubah '
                'Lokasi. Kota tersimpan di perangkat dan ikut terhapus bila '
                'Anda menghapus data aplikasi.',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Yang tidak kami lakukan'),
          paragraphs: const [
            'Kami tidak menjual data Anda. Data hanya dikirim ke layanan yang '
                'diperlukan untuk menjalankan fitur, misalnya Firebase bila '
                'Anda memilih masuk. Kami tidak menggunakan analitik pihak '
                'ketiga. Iklan yang tampil di aplikasi ini berasal dari Google '
                'AdMob dan diatur oleh Google, bukan oleh kami.',
            'Foto yang Anda pilih lewat Edit Profil hanya disimpan di perangkat '
                'dan tidak diunggah. Foto dari akun Google bila tersedia hanya '
                'ditampilkan, bukan disimpan di server kami. Aplikasi tidak '
                'meminta izin lokasi, tidak merekam audio, dan tidak membaca '
                'kontak.',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Menghapus data'),
          paragraphs: const [
            'Pengaturan lalu Hapus Akun menghapus akun beserta seluruh data '
                'yang tersimpan di server, dan data di perangkat ini juga ikut '
                'terhapus. Tindakan ini tidak bisa dibatalkan.',
            'Kalau Anda hanya ingin keluar dan kembali nanti, pakai tombol '
                'Keluar. Data lokal Anda tetap ada.',
            'Menghapus aplikasi akan sekaligus menghapus seluruh data yang '
                'tersimpan, termasuk riwayat, bookmark, masjid favorit, dan '
                'unduhan audio.',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Perubahan kebijakan'),
          paragraphs: const [
            'Jika kebijakan ini berubah, isinya akan diperbarui di halaman ini '
                'bersama nomor versi aplikasi.',
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/feedback'),
            icon: Icon(Icons.mail_outline_rounded, size: 18),
            label: Text(terjemahTeks('Ada pertanyaan? Kirim masukan')),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Tentang Aplikasi
// ---------------------------------------------------------------------------

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    return SupportScaffold(
      icon: Icons.info_rounded,
      eyebrow: strings(context).tentang,
      title: strings(context).tentangAplikasi,
      children: [
        // Kartu identitas: logo, nama, versi.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primary, AppColors.primaryDark],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const QuranLogo(size: 72),
              const SizedBox(height: 14),
              const Text(
                'Istiqamah',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  AppVersion.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Baca, dengarkan, dan dekatkan diri dengan Al-Qur\'an.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Apa isi aplikasi ini'),
          paragraphs: const [
            'Istiqamah adalah aplikasi ibadah yang dirancang agar ringan dan '
                'bisa dipakai di mana saja, bahkan tanpa internet untuk bagian '
                'yang sudah diunduh.',
          ],
          bullets: const [
            'Al-Qur\'an lengkap 114 surah dengan terjemahan',
            'Murottal dengan sinkronisasi ayat dan mode offline',
            'Jadwal, pengingat, dan riwayat shalat',
            'Kumpulan doa harian dan tasbih digital',
            'Arah kiblat dan kalender hijriah',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Sumber data'),
          paragraphs: const [
            'Al-Qur\'an dan terjemahannya bersifat publik domain. Jadwal '
                'shalat dihitung dengan metode yang lazim dipakai di '
                'Indonesia, dan dapat disesuaikan dengan kota Anda.',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Kredit ikon'),
          paragraphs: const [
            'Sebagian ikon dalam aplikasi ini berasal dari Flaticon '
                '(www.flaticon.com) dan dipakai sesuai lisensinya. Terima '
                'kasih kepada para desainer yang membagikan karyanya.',
          ],
        ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Doa'),
          paragraphs: const [
            'Semoga aplikasi ini memudahkan, bukan menyulitkan. Kalau ada '
                'masukan, kritik, atau laporan bug, kami ingin mendengarnya.',
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => context.push('/feedback'),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            icon: Icon(Icons.mail_outline_rounded, size: 18),
            label: Text(terjemahTeks('Kirim Masukan')),
          ),
        ),
        const SizedBox(height: 16),
        // Iklan di akhir halaman Tentang, setelah versi dan sumber data.
        const BannerIklan(),
      ],
    );
  }
}

/// Baris pilihan kategori masukan: lingkaran radio + label, bisa diketuk
/// seluruh baris (bukan hanya lingkarannya) supaya mudah dipakai dengan jari.
class _CategoryOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary;
    final radius = BorderRadius.circular(AppRadius.lg);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? primary.withValues(alpha: 0.5)
                    : Colors.black.withValues(alpha: 0.05),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected ? primary : mutedTextColor(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Kirim Masukan
// ---------------------------------------------------------------------------

/// Halaman kirim masukan. Isi compose menjadi draf email, lalu dibuka lewat
/// aplikasi email pengguna. Tidak ada server yang menerima data ini, jadi
/// pengguna tetap memegang kendali atas apa yang dikirim.
class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  static const _categories = [
    'Saran Fitur',
    'Laporan Bug',
    'Pertanyaan',
    'Lainnya'
  ];

  final TextEditingController _message = TextEditingController();
  String _category = _categories.first;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _message.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);

    final subject = 'Istiqamah - $_category';
    final uri = Uri(
      scheme: 'mailto',
      path: kFeedbackEmail,
      queryParameters: {'subject': subject, 'body': body},
    );

    var launched = false;
    try {
      launched = await launchUrl(uri);
    } catch (_) {
      launched = false;
    }
    if (!mounted) return;
    setState(() => _sending = false);

    if (launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(terjemahTeks('Email masukan dibuka di aplikasi Anda'))),
      );
    } else {
      // Tidak ada aplikasi email: tampilkan alamat tujuan agar bisa disalin.
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl)),
          title: Text(terjemahTeks('Tidak ada aplikasi email')),
          content: const Text(
            'Tidak dapat membuka aplikasi email di perangkat ini.\n\n'
            'Silakan tulis masukan Anda ke alamat:\n$kFeedbackEmail',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(terjemahTeks('Tutup')),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final muted = mutedTextColor(context);
    return SupportScaffold(
      icon: Icons.rate_review_rounded,
      eyebrow: strings(context).terjemah('Masukan'),
      title: strings(context).terjemah('Kirim Masukan'),
      subtitle:
          strings(context).terjemah('Saran, laporan bug, atau pertanyaan'),
      children: [
        _InfoCard(
          title: strings(context).terjemah('Pilih kategori'),
          paragraphs: const [
            'Kategori membantu kami menindaklanjuti masukan Anda lebih cepat.',
          ],
        ),
        const SizedBox(height: 4),
        // Pilihan radio memakai kartu sendiri karena perlu bisa diketuk,
        // berbeda dari daftar teks di [_InfoCard].
        for (final c in _categories)
          _CategoryOption(
            label: c,
            selected: _category == c,
            onTap: () => setState(() => _category = c),
          ),
        const SizedBox(height: 12),
        _InfoCard(
          title: strings(context).terjemah('Isi masukan'),
          paragraphs: const [
            'Tulis sedetail mungkin. Untuk laporan bug, sebutkan perangkat dan '
                'langkah yang sudah dilakukan sebelum masalah muncul.',
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _message,
          minLines: 6,
          maxLines: 12,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: 'Tulis masukan Anda di sini...',
            hintStyle: TextStyle(color: muted, fontSize: 13.5),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide:
                  BorderSide(color: Colors.black.withValues(alpha: 0.08)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide:
                  BorderSide(color: Colors.black.withValues(alpha: 0.08)),
            ),
          ),
          style: const TextStyle(fontSize: 13.5, height: 1.5),
        ),
        const SizedBox(height: 12),
        Text(
          'Masukan akan dibuka di aplikasi email Anda sebagai draf. Tidak ada '
          'data yang dikirim langsung dari aplikasi ini.',
          style: TextStyle(fontSize: 12, height: 1.5, color: muted),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _sending ? null : _send,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: _sending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded, size: 18),
            label: Text(_sending ? 'Membuka email...' : 'Kirim Lewat Email'),
          ),
        ),
      ],
    );
  }
}
