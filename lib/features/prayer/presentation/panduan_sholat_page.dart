import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/app_bottom_nav.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/modern_card.dart';
import '../../../shared/widgets/section_title.dart';
import '../../ads/banner_iklan.dart';
import 'bacaan_nonquran.dart';
import 'panduan_bacaan.dart';
import 'skema_posisi_sholat.dart';

/// Rangkaian sholat untuk satu waktu: sunnah, fardhu, sunnah, witir.
class _Rangkaian {
  const _Rangkaian(this.nama, this.raka, this.keterangan);

  final String nama;
  final int raka;
  final String keterangan;
}

/// Data lengkap tata cara untuk satu jenis sholat.
class _TataCara {
  const _TataCara({
    required this.nama,
    required this.icon,
    required this.waktu,
    required this.rangkaian,
    required this.catatan,
  });

  final String nama;
  final IconData icon;
  final String waktu;
  final List<_Rangkaian> rangkaian;
  final String catatan;
}

/// Langkah yang berlaku untuk semua sholat, dihitung dalam satu rakaat.
///
/// Catatan penting soal Al-Fatihah: Al-Fatihah dibaca di SETIAP rakaat,
/// bukan hanya di rakaat pertama. Yang berubah adalah letak basmalah, di
/// rakaat pertama basmalah dibaca sebagai ayat 1 Al-Fatihah, sedangkan di
/// rakaat berikutnya basmalah dibaca sendiri sebelum Al-Fatihah.
const List<String> _langkahUmum = [
  'Niat di dalam hati, tidak perlu diucapkan.',
  'Takbiratul Ihram: angkat kedua tangan, ucapkan "Allahu Akbar".',
  'Doa iftitah, sunnah, dibaca sambil berdiri.',
  'Ta\'awudz, basmalah, lalu Al-Fatihah pada setiap rakaat.',
  'Ruku: condongkan badan, tangan berpegangan pada lutut, tasbih tiga kali.',
  'I\'tidal: bangkit dari ruku, membaca "Sami\'allahu liman hamidah, '
      'rabbana wa lakal hamd".',
  'Sujud pertama: dahi, hidung, kedua telapak tangan, kedua lutut, dan '
      'ujung kaki menyentuh lantai.',
  'Duduk di antara dua sujud, membaca "Rabbighfir li".',
  'Sujud kedua, sama seperti sujud pertama.',
  'Tasyahhud awal pada rakaat kedua (untuk sholat 3 atau 4 rakaat), lalu '
      'berdiri untuk rakaat berikutnya.',
  'Tasyahhud akhir di rakaat terakhir, dilanjutkan shalawat, doa, lalu salam.',
];

/// Panduan wudhu, syarat sholat, dan tata cara setiap waktu sholat.
class PanduanSholatPage extends StatefulWidget {
  const PanduanSholatPage({super.key});

  @override
  State<PanduanSholatPage> createState() => _PanduanSholatPageState();
}

class _PanduanSholatPageState extends State<PanduanSholatPage> {
  int _terbuka = 0;

  static const List<_TataCara> _daftar = [
    _TataCara(
      nama: 'Subuh',
      icon: Icons.wb_twilight_rounded,
      waktu: '2 rakaat, dari terbit fajar sampai matahari terbit',
      rangkaian: [
        _Rangkaian('Sunnah', 2, 'Qabliyah, sebelum sholat fardhu'),
        _Rangkaian('Fardhu', 2, 'Wajib bagi yang balig'),
      ],
      catatan: 'Sunnah qabliyah 2 rakaat. Tidak ada sunnah ba\'diyah setelah '
          'Subuh.',
    ),
    _TataCara(
      nama: 'Dzuhur',
      icon: Icons.wb_sunny_rounded,
      waktu: '4 rakaat, setelah matahari melewati zenit',
      rangkaian: [
        _Rangkaian('Sunnah', 4, '2 rakaat qabliyah + 2 rakaat ba\'diyah'),
        _Rangkaian('Fardhu', 4, 'Wajib'),
      ],
      catatan: 'Sunnah rawatib yang ditekankan: 2 rakaat sebelum dan 2 rakaat '
          'sesudah Dzuhur.',
    ),
    _TataCara(
      nama: 'Ashar',
      icon: Icons.wb_cloudy_rounded,
      waktu: '4 rakaat, setelah panjang bayangan sama dengan bendanya',
      rangkaian: [
        _Rangkaian('Sunnah', 4, 'Qabliyah, sebelum sholat fardhu'),
        _Rangkaian('Fardhu', 4, 'Wajib'),
      ],
      catatan: 'Sunnah qabliyah 4 rakaat, hukumnya sunnah ghairu muakkadah. '
          'Tidak ada sunnah ba\'diyah setelah Ashar.',
    ),
    _TataCara(
      nama: 'Maghrib',
      icon: Icons.wb_twilight_outlined,
      waktu: '3 rakaat, setelah matahari terbenam',
      rangkaian: [
        _Rangkaian('Fardhu', 3, 'Wajib'),
        _Rangkaian('Sunnah', 2, 'Ba\'diyah, setelah sholat fardhu'),
      ],
      catatan: 'Sunnah ba\'diyah 2 rakaat setelah Maghrib. Tidak ada sunnah '
          'qabliyah yang ditekankan sebelum Maghrib.',
    ),
    _TataCara(
      nama: 'Isya',
      icon: Icons.nightlight_round,
      waktu: '4 rakaat, setelah hilangnya cahaya merah di ufuk',
      rangkaian: [
        _Rangkaian('Sunnah', 4, '2 rakaat qabliyah + 2 rakaat ba\'diyah'),
        _Rangkaian('Fardhu', 4, 'Wajib'),
        _Rangkaian('Witir', 1, 'Sunnah, setelah Isya'),
      ],
      catatan: 'Sunnah rawatib 2 rakaat sebelum dan 2 rakaat sesudah Isya. '
          'Witir 1 rakaat setelah Isya, hukumnya sunnah muakkadah.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          AppPageHeader(
            icon: Icons.menu_book_rounded,
            title: strings(context).panduanSholat,
            subtitle: Text(strings(context).panduanSub),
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
                  icon: Icons.water_drop_rounded,
                  judul: 'Cara Wudhu',
                  baris: const [
                    'Niat di dalam hati.',
                    'Cuci tangan sampai pergelangan tangan.',
                    'Basahi muka seluruhnya.',
                    'Cuci kedua lengan sampai siku.',
                    'Usap kepala seluruhnya.',
                    'Cuci bagian dalam dan luar telinga.',
                    'Basahi kaki sampai pergelangan, kanan lalu kiri.',
                  ],
                  catatan:
                      'Kalau wudhu batal di tengah, ulangi dari awal. Jangan '
                      'melanjutkan dari bagian terakhir, karena urutan dan '
                      'kesinambungan wudhu sudah terputus.',
                ),
                const SizedBox(height: 4),
                _kartu(
                  context,
                  icon: Icons.menu_book_rounded,
                  judul: 'Syarat Sholat',
                  baris: const [
                    'Suci.',
                    'Berpakaian yang menutup aurat.',
                    'Berada di tempat yang boleh dipakai untuk sholat.',
                    'Sudah masuk waktunya.',
                    'Niat.',
                    'Menghadap kiblat.',
                  ],
                  catatan: 'Syarat ini berlaku untuk semua sholat, baik fardhu '
                      'maupun sunnah. Kalau salah satu syarat tidak terpenuhi, '
                      'sholat tidak sah dan harus diulang.',
                ),
                _kartu(
                  context,
                  icon: Icons.warning_amber_rounded,
                  judul: 'Perhatian',
                  baris: const [],
                  catatan:
                      'Tulisan dan bacaan pada panduan ini bisa saja masih ada '
                      'yang salah, kurang tepat, atau berbeda dengan yang '
                      'diajarkan di tempatmu. Jangan langsung dijadikan '
                      'patokan tunggal. Silakan tanya ustaz, kiai, atau pemuka '
                      'agama di lingkungan kamu untuk memastikan bacaannya.',
                ),
                const SizedBox(height: 20),
                const SectionTitle(
                  'Tata Cara Sholat',
                  subtitle: 'Pilih waktu sholat untuk melihat rangkaiannya',
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _daftar.length; i++)
                  _tataCard(context, i, _daftar[i]),
                const SizedBox(height: 20),
                _kartu(
                  context,
                  icon: Icons.accessibility_new_rounded,
                  judul: 'Posisi Tubuh',
                  baris: const [],
                  catatan: 'Gambar di bawah adalah gambar vektor yang digambar '
                      'aplikasi sendiri, bukan foto orang. Tujuannya hanya '
                      'menunjukkan urutan dan arah tubuh.',
                ),
                const SizedBox(height: 4),
                const _KartuBungkus(child: SkemaPosisiSholat()),
                const SizedBox(height: 20),
                const SectionTitle(
                  'Bacaan Sholat',
                  subtitle: 'Niat, rukun, dan doa sesuai waktu sholat',
                ),
                const SizedBox(height: 10),
                _timeTabBar(),
                const SizedBox(height: 14),
                for (final b in _bacaanUntuk(_waktuAktif))
                  _bacaanKartu(context, b),
                const SizedBox(height: 12),
                _kartu(
                  context,
                  icon: Icons.menu_book_rounded,
                  judul: 'Surah Pilihan untuk Rakaat Kedua',
                  baris: const [],
                  catatan:
                      'Sunnah. Boleh diganti surah lain yang pendek. Tekan '
                      'nama surah untuk membuka isinya.',
                ),
                const SizedBox(height: 4),
                for (final b in _surahPilihan) _bacaanKartu(context, b),
                const SizedBox(height: 20),
                _kartu(
                  context,
                  icon: Icons.info_outline_rounded,
                  judul: 'Sumber',
                  baris: const [],
                  catatan:
                      'Ayat Al-Qur\'an pada halaman ini dibaca dari asset yang '
                      'sama dengan halaman baca Al-Qur\'an, sehingga teksnya '
                      'pasti sama. Bacaan selain ayat disusun mengikuti rujukan '
                      'di bagian bawah. Kalau ada yang berbeda dengan '
                      'lingkunganmu, tanyakan kepada pemuka agama setempat.',
                ),
                const SizedBox(height: 4),
                const _KartuBungkus(child: _DaftarSumber()),
                const SizedBox(height: 24),
                _kartu(
                  context,
                  icon: Icons.error_outline_rounded,
                  judul: 'Yang sering keliru',
                  baris: const [
                    'Tidak membaca Al-Fatihah di salah satu rakaat.',
                    'Ragu jumlah rakaat lalu mengulang sholat tanpa pedoman.',
                    'Meninggalkan tasyahhud akhir atau salam.',
                    'Terburu-buru sehingga tuma\'ninah tidak tercapai.',
                    'Mengucapkan salam sebelum tasyahhud akhir dan doa selesai.',
                    'Tidak membaca shalawat pada tasyahhud akhir.',
                  ],
                  catatan:
                      'Kekurangan pada rukun bisa membuat sholat tidak sah '
                      'dan harus diulang. Kekurangan pada sunnah tidak '
                      'membatalkan, tetapi mengurangi kesempurnaan sholat.',
                ),
                const SizedBox(height: 16),
                // Iklan di akhir panduan, setelah seluruh materi selesai.
                const BannerIklan(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }

  Widget _kartu(
    BuildContext context, {
    required IconData icon,
    required String judul,
    required List<String> baris,
    required String catatan,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    return ModernCard(
      radius: 20,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final b in baris)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: TextStyle(color: primary, height: 1.45)),
                  Expanded(
                    child: Text(
                      b,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: bodyTextColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color:
                    AppColors.primary.withValues(alpha: isDark ? 0.24 : 0.10),
              ),
            ),
            child: Text(
              catatan,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: scheme.onSurface.withValues(alpha: 0.80),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tataCard(BuildContext context, int index, _TataCara data) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;
    final terbuka = _terbuka == index;

    return ModernCard(
      radius: 20,
      margin: const EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _terbuka = terbuka ? -1 : index),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary
                          .withValues(alpha: isDark ? 0.18 : 0.09),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary
                            .withValues(alpha: isDark ? 0.28 : 0.12),
                      ),
                    ),
                    child: Icon(data.icon, color: primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sholat ${data.nama}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.waktu,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    terbuka
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: primary,
                  ),
                ],
              ),
            ),
          ),
          if (terbuka) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('RANGKAPAN SHOLAT'),
                  const SizedBox(height: 12),
                  for (final r in data.rangkaian)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: r.nama == 'Fardhu'
                                  ? AppColors.primary
                                  : AppColors.primary
                                      .withValues(alpha: isDark ? 0.18 : 0.10),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              '${r.nama} ${r.raka}x',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color:
                                    r.nama == 'Fardhu' ? Colors.white : primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              r.keterangan,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: scheme.onSurface.withValues(alpha: 0.82),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.gold
                          .withValues(alpha: isDark ? 0.14 : 0.10),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: AppColors.gold
                            .withValues(alpha: isDark ? 0.30 : 0.24),
                      ),
                    ),
                    child: Text(
                      data.catatan,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _label('LANGKAH PER RAKAAT'),
                  const SizedBox(height: 12),
                  for (var i = 0; i < _langkahUmum.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _langkahUmum[i],
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: scheme.onSurface.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _label(String teks) => Text(
        teks,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: accentColorOnSurface(context),
        ),
      );

  // ======================================================================
  // Bacaan sholat
  // ======================================================================

  /// Urutan waktu sholat. Indeksnya dipakai [BacaanNonQuran.niatUntuk].
  static const _waktu = ['Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];

  /// Waktu sholat yang sedang dipilih di bagian bacaan.
  int _waktuAktif = 0;

  /// Surah pilihan yang boleh dibaca di rakaat kedua dan seterusnya.
  ///
  /// Teks Arabnya diambil dari asset Al-Qur'an lewat [Bacaan.dariQuran],
  /// bukan ditulis di sini.
  static const List<Bacaan> _surahPilihan = [
    Bacaan(
      judul: 'Surah Al-Ikhlas',
      latin: 'Qul huwa Allaahu ahad.',
      surah: 112,
      catatan: 'Sunnah, boleh diganti surah lain yang pendek.',
    ),
    Bacaan(
      judul: 'Surah Al-Kafirun',
      latin: 'Qul yaa ayyuhal kaafirun.',
      surah: 109,
      catatan: 'Sunnah, boleh diganti surah lain.',
    ),
    Bacaan(
      judul: 'Surah Al-Falaq',
      latin: 'Qul a‘udzu birabbil falaq.',
      surah: 113,
      catatan: 'Sunnah, boleh diganti surah lain.',
    ),
    Bacaan(
      judul: 'Surah An-Nas',
      latin: 'Qul a‘udzu birabbin naas.',
      surah: 114,
      catatan: 'Sunnah, boleh diganti surah lain.',
    ),
    Bacaan(
      judul: 'Ayat Kursi (2:255)',
      latin: 'Allaahu laa ilaaha illa Huwal Hayyul Qayyum.',
      surah: 2,
      ayat: 255,
      catatan: 'Sunnah, sering dibaca setelah shalat.',
    ),
  ];

  /// Menggabungkan seluruh bacaan untuk waktu yang dipilih.
  ///
  /// Teks Arab ayat diambil dari asset lewat [Bacaan.dariQuran] supaya tidak
  /// ada salinan kedua yang bisa berbeda dari halaman baca Al-Qur'an.
  List<Bacaan> _bacaanUntuk(int waktu) {
    final jam = waktu.clamp(0, _waktu.length - 1);
    return [
      Bacaan(
        judul: 'Niat Sholat ${_waktu[jam]}',
        arab: BacaanNonQuran.niatUntuk(jam),
        latin: BacaanNonQuran.latinNiatUntuk(jam),
        arti: BacaanNonQuran.artiNiatUntuk(jam),
        catatan: BacaanNonQuran.catatanNiat,
      ),
      const Bacaan(
        judul: 'Takbiratul Ihram',
        arab: BacaanNonQuran.takbir,
        latin: BacaanNonQuran.latinTakbir,
        arti: BacaanNonQuran.artiTakbir,
        catatan: BacaanNonQuran.catatanTakbir,
      ),
      const Bacaan(
        judul: 'Doa Iftitah',
        arab: BacaanNonQuran.iftitah,
        latin: BacaanNonQuran.latinIftitah,
        arti: BacaanNonQuran.artiIftitah,
        catatan: BacaanNonQuran.catatanIftitah,
      ),
      const Bacaan(
        judul: 'Doa Iftitah (Pilihan Lain)',
        arab: BacaanNonQuran.iftitahAlternatif,
        latin: BacaanNonQuran.latinIftitahAlternatif,
        arti: BacaanNonQuran.artiIftitahAlternatif,
        catatan: BacaanNonQuran.catatanIftitahAlternatif,
      ),
      const Bacaan(
        judul: 'Ta\'awudz',
        arab: BacaanNonQuran.taawudz,
        latin: BacaanNonQuran.latinTaawudz,
        arti: BacaanNonQuran.artiTaawudz,
        catatan: 'Dibaca sebelum basmalah pada rakaat pertama.',
      ),
      const Bacaan(
        judul: 'Bismillah',
        arab: BacaanNonQuran.bismillah,
        latin: BacaanNonQuran.latinBismillah,
        arti: BacaanNonQuran.artiBismillah,
        catatan: 'Dibaca sebelum Al-Fatihah.',
      ),
      const Bacaan(
        judul: 'Surah Al-Fatihah',
        latin: 'Alhamdu lillaahi Rabbil \'aalamiin.',
        arti: 'Dibaca di setiap rakaat.',
        catatan: 'Di rakaat pertama basmalah dibaca sebagai ayat 1. Di rakaat '
            'berikutnya basmalah dibaca sendiri sebelum Al-Fatihah.',
        surah: 1,
      ),
      const Bacaan(
        judul: 'Tasbih Ruku',
        arab: BacaanNonQuran.tasbihRuku,
        latin: BacaanNonQuran.latinTasbihRuku,
        arti: BacaanNonQuran.artiTasbihRuku,
        catatan: BacaanNonQuran.catatanTasbihRuku,
      ),
      const Bacaan(
        judul: 'I\'tidal',
        arab: BacaanNonQuran.itidal,
        latin: BacaanNonQuran.latinItidal,
        arti: BacaanNonQuran.artiItidal,
        catatan: BacaanNonQuran.catatanItidal,
      ),
      const Bacaan(
        judul: 'Tasbih Sujud',
        arab: BacaanNonQuran.tasbihSujud,
        latin: BacaanNonQuran.latinTasbihSujud,
        arti: BacaanNonQuran.artiTasbihSujud,
        catatan: BacaanNonQuran.catatanTasbihSujud,
      ),
      const Bacaan(
        judul: 'Doa Tambahan Saat Sujud',
        arab: BacaanNonQuran.doaSujud,
        latin: BacaanNonQuran.latinDoaSujud,
        arti: BacaanNonQuran.artiDoaSujud,
        catatan: BacaanNonQuran.catatanDoaSujud,
      ),
      const Bacaan(
        judul: 'Duduk di Antara Dua Sujud',
        arab: BacaanNonQuran.tasbihDuduk,
        latin: BacaanNonQuran.latinTasbihDuduk,
        arti: BacaanNonQuran.artiTasbihDuduk,
        catatan: BacaanNonQuran.catatanTasbihDuduk,
      ),
      const Bacaan(
        judul: 'Tasyahhud Awal',
        arab: BacaanNonQuran.tasyahhudAwal,
        latin: BacaanNonQuran.latinTasyahhudAwal,
        arti: BacaanNonQuran.artiTasyahhudAwal,
        catatan: BacaanNonQuran.catatanTasyahhudAwal,
      ),
      const Bacaan(
        judul: 'Shalawat Ibrahimiyah',
        arab: BacaanNonQuran.shalawatIbrahimiyah,
        latin: BacaanNonQuran.latinShalawatIbrahimiyah,
        arti: BacaanNonQuran.artiShalawatIbrahimiyah,
        catatan: BacaanNonQuran.catatanShalawatIbrahimiyah,
      ),
      const Bacaan(
        judul: 'Doa Duduk Terakhir',
        arab: BacaanNonQuran.doaDuduk,
        latin: BacaanNonQuran.latinDoaDuduk,
        arti: BacaanNonQuran.artiDoaDuduk,
        catatan: BacaanNonQuran.catatanDoaDuduk,
      ),
      const Bacaan(
        judul: 'Salam',
        arab: BacaanNonQuran.salam,
        latin: BacaanNonQuran.latinSalam,
        arti: BacaanNonQuran.artiSalam,
        catatan: BacaanNonQuran.catatanSalam,
      ),
      const Bacaan(
        judul: 'Istighfar',
        arab: BacaanNonQuran.istighfar,
        latin: BacaanNonQuran.latinIstighfar,
        arti: BacaanNonQuran.artiIstighfar,
        catatan: BacaanNonQuran.catatanIstighfar,
      ),
      const Bacaan(
        judul: 'Tasbih Setelah Salam',
        arab: BacaanNonQuran.tasbihSalam,
        latin: BacaanNonQuran.latinTasbihSalam,
        arti: BacaanNonQuran.artiTasbihSalam,
        catatan: BacaanNonQuran.catatanTasbihSalam,
      ),
    ];
  }

  /// Baris pilihan waktu sholat untuk bagian bacaan.
  Widget _timeTabBar() => SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (var i = 0; i < _waktu.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: _waktuAktif == i,
                  showCheckmark: false,
                  label: Text(_waktu[i]),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _waktuAktif == i
                        ? Colors.white
                        : Theme.of(context).colorScheme.primary,
                  ),
                  selectedColor: Theme.of(context).colorScheme.primary,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.08),
                  side: BorderSide(
                    color: _waktuAktif == i
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.2),
                  ),
                  onSelected: (_) => setState(() => _waktuAktif = i),
                ),
              ),
          ],
        ),
      );

  /// Kartu satu bacaan: judul, teks Arab, latin, arti, dan catatan.
  Widget _bacaanKartu(BuildContext context, Bacaan b) {
    final isi = b.dariQuran();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

    return ModernCard(
      radius: 20,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            b.judul,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.15,
            ),
          ),
          if (isi.arab.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color:
                    AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      AppColors.primary.withValues(alpha: isDark ? 0.24 : 0.10),
                ),
              ),
              child: Text(
                isi.arab,
                // Arah teks dituliskan eksplisit supaya huruf Arab
                // disambung dan dibaca dari kanan ke kiri, bukan
                // hasil tebakan mesin atas isi string.
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.9,
                  fontWeight: FontWeight.w500,
                  fontFamilyFallback: kFontCadanganArab,
                ),
              ),
            ),
          ],
          if (isi.latin.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              isi.latin,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                fontStyle: FontStyle.italic,
                color: scheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ],
          if (isi.arti.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              isi.arti,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: bodyTextColor(context),
              ),
            ),
          ],
          if (isi.catatan != null && isi.catatan!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: isDark ? 0.14 : 0.09),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: isDark ? 0.28 : 0.20),
                ),
              ),
              child: Text(
                isi.catatan!,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.5,
                  color: gold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pembungkus kartu untuk konten yang bukan daftar bullet.
class _KartuBungkus extends StatelessWidget {
  const _KartuBungkus({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      radius: 20,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }
}

/// Daftar sumber rujukan, ditampilkan di bagian bawah halaman.
class _DaftarSumber extends StatelessWidget {
  const _DaftarSumber();

  static const List<(String, String)> _items = [
    (
      'Ayat Al-Qur\'an',
      'Dibaca dari asset aplikasi ini, sama dengan halaman baca Al-Qur\'an. '
          'Tidak ada teks ayat yang diketik ulang di halaman panduan.',
    ),
    (
      'Kalimat bacaan yang bukan ayat',
      'Niat, takbiratul ihram, doa iftitah, ta\'awudz, basmalah, tasbih ruku '
          'dan sujud, i\'tidal, doa duduk di antara dua sujud, tasyahhud, '
          'shalawat Ibrahimiyah, doa sebelum salam, dan salam disusun ulang '
          'mengikuti rujukan di bawah. Ditulis dalam huruf Arab ringkas agar '
          'mudah dibaca pemula, disertai ejaan latin dan artinya.',
    ),
    (
      'Rujukan bacaan',
      'NU Online Jabar, "Tuntunan Shalat Lengkap dengan Bacaannya dari Takbir '
          'Sampai Salam" (jabar.nu.or.id), dan Muslim.or.id, "Bacaan Salat '
          'Sesuai Sunnah Nabi" (muslim.or.id/108524). Keduanya dipakai untuk '
          'memastikan teks Arab, urutan, dan arti bacaan.',
    ),
    (
      'Ketentuan jumlah rakaat',
      'Fardhu Subuh 2, Dzuhur 4, Ashar 4, Maghrib 3, dan Isya 4 rakaat. '
          'Sunnah rawatib: Subuh 2 qabliyah; Dzuhur 2 qabliyah + 2 ba\'diyah; '
          'Ashar 4 qabliyah; Maghrib 2 ba\'diyah; Isya 2 qabliyah + 2 '
          'ba\'diyah. Witir 1 rakaat setelah Isya, hukumnya sunnah.',
    ),
    (
      'Gambar posisi tubuh',
      'Ikon posisi tubuh disiapkan sebagai aset lokal aplikasi, bukan foto '
          'orang. Tujuannya hanya urutan dan arah tubuh, bukan contoh gerakan '
          'sempurna.',
    ),
    (
      'Catatan penting',
      'Panduan ini hanya ringkasan dan bisa saja masih mengandung kesalahan. '
          'Untuk ketepatan gerakan dan bacaan, silakan tanya ustaz, kiai, atau '
          'pemuka agama di lingkungan kamu, dan ikuti bimbingan mereka.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (judul, isi) in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isi,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: onSurface.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
