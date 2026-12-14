import 'package:flutter/material.dart';

import '../../core/splash_state.dart';
import 'layanan_app_open.dart';

/// Mengatur kapan App Open Ad ditampilkan.
///
/// Dipasang sebagai pembungkus seluruh aplikasi, bukan di dalam halaman mana
/// pun, karena iklannya muncul saat aplikasi masuk ke latar depan — bukan
/// saat pengguna menekan tombol tertentu.
///
/// Urutan waktu yang dijaga:
///
///  1. Aplikasi dibuka, layar splash tampil (2,5 detik).
///  2. Iklan dimuat di latar belakang selama splash itu berjalan.
///  3. Setelah splash selesai, jika iklannya sudah siap, ia ditampilkan.
///
/// Kalau iklannya belum siap saat splash selesai, penampilannya menunggu
/// sampai siap — tapi tidak lebih lama dari batas tertentu. Aplikasi tidak
/// boleh menggantung gara-gara iklan yang lambat dimuat.
class PengaturAppOpen extends StatefulWidget {
  const PengaturAppOpen({super.key, required this.child});

  final Widget child;

  @override
  State<PengaturAppOpen> createState() => _PengaturAppOpenState();
}

class _PengaturAppOpenState extends State<PengaturAppOpen>
    with WidgetsBindingObserver {
  /// True kalau aplikasi sudah pernah masuk ke latar belakang sejak terakhir
  /// kali di resume.
  ///
  /// Ini yang membedakan dua keadaan yang kelihatan sama dari luar:
  ///
  ///  * **Aplikasi baru dibuka** (cold start). Flutter TIDAK mengirim
  ///    callback `resumed` untuk keadaan awal — aplikasi sudah `resumed` sejak
  ///    awal, dan callback hanya dikirim saat keadaan BERUBAH. Jadi kalau
  ///    penampilannya hanya dipasang di `resumed`, iklan pembuka tidak akan
  ///    pernah muncul saat aplikasi dibuka. Itu sebabnya permintaan ini
  ///    dipanggil langsung dari [initState].
  ///
  ///  * **Pengguna kembali dari aplikasi lain**. Flutter mengirim
  ///    `paused` lalu `resumed`. Di sinilah penanda ini bernilai true.
  bool _sudahPernahJeda = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Iklan dimuat selama layar splash masih tampil, jadi saat splash selesai
    // iklannya kemungkinan besar sudah siap.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Penanda splash diSet ulang supaya nilai dari sesi sebelumnya tidak
      // ikut terbawa. Tanpa ini, splash kedua akan langsung dianggap selesai.
      SplashState.reset();
      LayananAppOpen.instance.muat();
      // Pembukaan pertama aplikasi: di sinilah iklan pembuka seharusnya
      // muncul. Bukan di `resumed`, karena Flutter tidak pernah mengirim
      // callback itu untuk keadaan awal.
      _mungkinTampilkan(dariLatarBelakang: false);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('App Open Ad: siklus hidup -> $state');
    switch (state) {
      // `inactive` sengaja tidak ditangani di sini. State itu muncul ketika
      // aplikasi kehilangan fokus tapi masih terlihat, misalnya ketika dialog
      // sistem muncul di atasnya atau layar adzan penuh dibuka. Pengguna belum
      // meninggalkan aplikasi, jadi tidak ada alasan menampilkan iklan.
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        // Dicatat HANYA saat transisi masuk latar belakang untuk pertama
        // kalinya.
        //
        // Android mengirim `hidden` juga saat aplikasi KEMBALI ke foreground,
        // tepat sebelum `resumed`. Kalau timestampnya ditulis ulang di situ,
        // durasi latar belakang jadi terukur 0 milidetik, dan aturan "cukup
        // lama di latar belakang" akan selalu menolak. Iklan pembukanya pun
        // tidak akan pernah muncul.
        //
        // Karena itu pencatatan hanya dilakukan sekali per sesi latar
        // belakang, ditandai dengan [_sudahPernahJeda].
        if (!_sudahPernahJeda) {
          _sudahPernahJeda = true;
          LayananAppOpen.instance.catatPindahLatarBelakang();
        }
        break;
      case AppLifecycleState.resumed:
        // Hanya perlakukan sebagai kembalinya pengguna kalau aplikasi
        // belakang. Selama startup, transisi splash ke beranda juga
        // memicu `resumed` — tanpa `paused` sebelumnya — dan itu BUKAN
        // kembalinya pengguna dari aplikasi lain.
        //
        // Tanpa pemeriksaan ini, ada dua percobaan penampilan: yang pertama
        // dari [initState] dan yang kedua dari `resumed` ini. Percobaan kedua
        // berjalan setelah penanda "pembukaan pertama" dipakai, sehingga
        // aturan lewati pembukaan pertama justru jadi tidak berlaku.
        if (!_sudahPernahJeda) {
          debugPrint('App Open Ad: resumed saat startup, dilewati.');
          break;
        }
        _sudahPernahJeda = false;
        _mungkinTampilkan(dariLatarBelakang: true);
        break;
      default:
        break;
    }
  }

  /// Tampilkan iklan kalau syaratnya terpenuhi.
  ///
  /// [dariLatarBelakang] membedakan dua keadaan yang sangat berbeda bagi
  /// pengguna:
  ///
  ///  * **Baru dibuka.** Pengguna sengaja membuka aplikasi. Ini saat yang
  ///    paling tepat untuk menunjukkan iklan pembuka.
  ///  * **Kembali dari aplikasi lain.** Pengguna baru saja berpindah aplikasi,
  ///    dan menunjukkan iklan tepat di sini sangat mengganggu. Karena itu
  ///    [LayananAppOpen.sudahCukupJeda] menolak kalau baru sebentar di
  ///    latar belakang.
  Future<void> _mungkinTampilkan({required bool dariLatarBelakang}) async {
    LayananAppOpen.instance.catatPercobaan();
    debugPrint(
      'App Open Ad: mencoba menampilkan (dariLatarBelakang=$dariLatarBelakang)',
    );

    // Jeda pendek supaya frame pertama sempat tergambar. Tanpa ini, iklan bisa
    // muncul sebelum apa pun yang terlihat, dan layar berkedip kosong sesaat.
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    if (dariLatarBelakang && !LayananAppOpen.instance.sudahCukupJeda()) {
      debugPrint('App Open Ad: dilewati, jeda latar belakang belum habis.');
      LayananAppOpen.tandaiFaseIklanSelesai();
      return;
    }

    // Dicatat sebelum menunggu iklan siap. Kalau pencatatan ini dilakukan
    // setelah iklan termuat, maka pada perangkat yang iklannya gagal dimuat,
    // pembukaan pertama tidak pernah ditandai — dan aturan "lewati pembukaan
    // pertama" lalu berlaku pada pembukaan kedua.
    final pembukaanPertama = await LayananAppOpen.instance.catatPembukaan();
    if (pembukaanPertama && !LayananAppOpen.tampilkanPadaPelancaranPertama) {
      debugPrint('App Open Ad dilewati pada pelancaran pertama.');
      LayananAppOpen.tandaiFaseIklanSelesai();
      return;
    }

    // Alur sudah siap menampilkan iklan. Dicatat sebelum menunggu iklannya
    // termuat, karena di lingkungan pengujian plugin AdMob tidak pernah
    // mengembalikan iklan sungguhan - jadi titik ini adalah satu-satunya yang
    // bisa diamati.
    //
    // Pencatatannya juga membuktikan bahwa alur ini TIDAK menunggu splash:
    // kalau masih ada gerbang splash, angka ini baru naik setelah 10 detik.
    LayananAppOpen.instance.catatSiapDitampilkan();

    // Menunggu iklan siap, dengan batas waktu supaya aplikasi tidak
    // menggantung gara-gara jaringan lambat.
    final siap = await LayananAppOpen.instance.tungguSiap();
    debugPrint('App Open Ad: siap? $siap');
    if (!siap) {
      LayananAppOpen.tandaiFaseIklanSelesai();
      return;
    }
    if (!mounted) return;

    // Kalau iklan tidak jadi ditampilkan (jeda belum habis, iklan hilang, atau
    // show() melempar), tidak ada callback AdMob yang menutup fase iklan.
    // Tanpa penanda ini splash menunggu selamanya. Tutup fase hanya kalau
    // iklan tidak tampil; kalau tampil, callback onAdDismissed yang menutupnya
    // supaya urutan "iklan dulu, baru splash" tetap terjaga.
    try {
      final ditampilkan = await LayananAppOpen.instance.tampilkan();
      debugPrint('App Open Ad: ditampilkan? $ditampilkan');
      if (!ditampilkan) LayananAppOpen.tandaiFaseIklanSelesai();
    } catch (e) {
      debugPrint('App Open Ad: galat saat menampilkan: $e');
      LayananAppOpen.tandaiFaseIklanSelesai();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
