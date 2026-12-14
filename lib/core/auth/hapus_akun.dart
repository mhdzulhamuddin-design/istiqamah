import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/prayer/data/prayer_local_datasource.dart';
import '../../features/quran/data/reading_local_datasource.dart';
import '../../features/settings/foto_profil_service.dart';
import 'auth_service.dart';

/// Hasil penghapusan akun, ditulis dalam bahasa pengguna.
///
/// Dipisah dari exception supaya layar tidak pernah menampilkan pesan teknis
/// Firebase seperti `requires-recent-login` kepada orang yang hanya ingin
/// menghapus akunnya.
enum HasilHapus {
  berhasil,

  /// Sesi sudah terlalu lama, jadi Firebase menolak menghapus akun. Pengguna
  /// harus masuk ulang lebih dulu.
  perluMasukUlang,

  /// Gagal karena jaringan atau sebab lain.
  gagal,
}

/// Menghapus akun beserta seluruh datanya.
///
/// Play Store mewajibkan setiap aplikasi yang punya fitur login untuk
/// menyediakan cara menghapus akun, dan itu bukan sekadar tombol yang
/// memanggil `signOut`. Kalau yang dihapus hanya sesi, data pengguna tetap
/// menumpuk di server tanpa ada jalan keluarnya.
///
/// Urutan penghapusan penting dan tidak boleh diacak:
///
///  1. **Data di Firestore dihapus lebih dulu.** Aturan keamanan mengizinkan
///     akses hanya selama `request.auth` masih ada dan uid-nya cocok. Begitu
///     [User.delete] dipanggil, token langsung dicabut dan semua permintaan
///     berikutnya ditolak. Kalau urutannya dibalik, data di server tidak akan
///     pernah terhapus.
///  2. **Foto profil dihapus** dari Storage dan perangkat, masih sebelum akun
///     dicabut karena aturan Storage butuh `request.auth` yang masih aktif.
///  3. **Akun Firebase dihapus.** Ini mencabut akun sepenuhnya, bukan cuma sesi
///     di perangkat ini.
///  4. **Data lokal dihapus.** Dilakukan setelah semuanya berhasil supaya
///     pengguna tidak kehilangan datanya kalau langkah pertama gagal dan
///     mencoba lagi nanti.
class PenghapusanAkun {
  PenghapusanAkun._({
    AuthService? auth,
    fs.FirebaseFirestore? firestore,
    ReadingLocalDatasource? bacaan,
    PrayerLocalDatasource? sholat,
  })  : _authKustom = auth,
        _firestoreKustom = firestore,
        _bacaanKustom = bacaan,
        _sholatKustom = sholat;

  static final PenghapusanAkun instance = PenghapusanAkun._();

  @visibleForTesting
  factory PenghapusanAkun.forTesting({
    AuthService? auth,
    fs.FirebaseFirestore? firestore,
    ReadingLocalDatasource? bacaan,
    PrayerLocalDatasource? sholat,
  }) =>
      PenghapusanAkun._(
        auth: auth,
        firestore: firestore,
        bacaan: bacaan,
        sholat: sholat,
      );

  final AuthService? _authKustom;
  final fs.FirebaseFirestore? _firestoreKustom;
  final ReadingLocalDatasource? _bacaanKustom;
  final PrayerLocalDatasource? _sholatKustom;

  AuthService get _auth => _authKustom ?? AuthService();
  fs.FirebaseFirestore get _fs =>
      _firestoreKustom ?? fs.FirebaseFirestore.instance;
  ReadingLocalDatasource get _bacaan =>
      _bacaanKustom ?? ReadingLocalDatasource.instance;
  PrayerLocalDatasource get _sholat =>
      _sholatKustom ?? PrayerLocalDatasource.instance;

  /// Awalan kunci SharedPreferences yang menyimpan daftar ID yang terakhir
  /// disinkronkan.
  ///
  /// Harus ikut dibersihkan bersama data. Kalau tidak, sinkron berikutnya
  /// akan menganggap semua dokumen lama sebagai "dihapus pengguna" dan
  /// menuliskan nisan untuk data yang memang sudah tidak ada.
  static const _kIdTersinkron = 'sync_ids_tersinkron';

  /// Koleksi yang dibuat aplikasi di bawah `users/{uid}`.
  ///
  /// Empat koleksi pertama ditulis `SinkronisasiService`. `check_in` ditulis
  /// `CheckInService`, jadi tidak masuk daftar `SinkronisasiService.koleksiDitulis`
  /// tetapi tetap wajib dihapus: kalau terlewat, tanggal check-in pengguna
  /// menggantung di server setelah akunnya dihapus.
  static const _koleksi = <String>[
    'bookmarks',
    'progress',
    'history',
    'prayerLogs',
    'check_in',
  ];

  /// Nama koleksi yang dihapus [hapusDataSinkronisasi].
  ///
  /// Diekspos supaya tes bisa membandingkannya dengan yang ditulis
  /// `SinkronisasiService`. Keduanya bisa berbeda tanpa ada yang memberi
  /// peringatan, dan akibatnya data pengguna menggantung di server selamanya.
  @visibleForTesting
  static List<String> get koleksiDiketahui => List.unmodifiable(_koleksi);

  /// Hapus seluruh dokumen yang disinkronkan untuk [uid].
  ///
  /// Dipisah dari [jalankan] supaya bisa diuji tanpa Firebase Auth. Penghapusan
  /// data adalah bagian yang paling berbahaya dari fitur ini — kalau satu
  /// koleksi terlewat, data pengguna meninggal selamanya di server tanpa jalan
  /// keluar — jadi bagian itu wajib ada tesnya sendiri.
  Future<void> hapusDataSinkronisasi(String uid) async {
    final root = _fs.collection('users').doc(uid);

    for (final nama in _koleksi) {
      await hapusKoleksi(uid, nama);
    }

    // Dokumen induk dihapus setelah subkoleksinya. Menghapus dokumen induk
    // TIDAK membuat subkoleksinya ikut hilang di Firestore sungguhan, jadi
    // urutan ini bukan sekadar soal kejelasan.
    await root.delete();
  }

  /// Koleksi yang diproses oleh pemanggilan [hapusDataSinkronisasi] terakhir.
  ///
  /// Hanya diisi kalau [catatKoleksiDiproses] dipasang. Tidak ada di produksi:
  ///Memelihara daftar ini tidak berguna bagi pengguna, dan hanya menambah memori
  /// yang tertahan selama proses aplikasi hidup.
  List<String>? _koleksiDiproses;

  @visibleForTesting
  set catatKoleksiDiproses(List<String>? daftar) => _koleksiDiproses = daftar;

  /// Hapus seluruh dokumen dalam satu subkoleksi milik [uid].
  ///
  /// Dipisah dari [hapusDataSinkronisasi] dengan alasan khusus, bukan sekadar
  /// biar rapi: `fake_cloud_firestore` yang dipakai tes **membuat** dokumen
  /// induk ikut menghapus subkoleksinya. Firestore sungguhan tidak begitu.
  ///
  /// Akibatnya, kalau tes memeriksa subkoleksi setelah dokumen induk dihapus,
  /// tesnya akan lulus walau perulangan penghapusan sama sekali tidak
  /// berjalan — persis bug yang paling harus dicek. Pemeriksaan tiap koleksi
  /// harus dilakukan tanpa menghapus dokumen induk, dan itulah yang dilakukan
  /// metode ini.
  @visibleForTesting
  Future<void> hapusKoleksi(String uid, String nama) {
    // Dicatat SETELAH penghapusan selesai, bukan sebelum. Kalau dicatat sebelum,
    // tes tetap lulus walau perulangan penghapusan tidak pernah jalan sama
    // sekali — daftar yang tercatat penuh padahal tidak ada yang dihapus.
    final hasil =
        _hapusKoleksi(_fs.collection('users').doc(uid).collection(nama));
    return hasil.whenComplete(() => _koleksiDiproses?.add(nama));
  }

  /// Hapus akun yang sedang masuk beserta data lokal dan data sinkronisasinya.
  Future<HasilHapus> jalankan() async {
    final user = _auth.currentUser;
    if (user == null) return HasilHapus.gagal;

    final uid = user.uid;

    try {
      await hapusDataSinkronisasi(uid);
    } on FirebaseAuthException catch (e) {
      // Sesi basi membuat penghapusan akun ditolak. Menampilkan kode error
      // mentah ke pengguna tidak berguna; yang harus dilakukan cuma masuk
      // ulang.
      debugPrint('hapus data ditolak Firebase: ${e.code}');
      return e.code == 'requires-recent-login'
          ? HasilHapus.perluMasukUlang
          : HasilHapus.gagal;
    } catch (e, st) {
      debugPrint('hapus data Firestore gagal: $e\n$st');
      return HasilHapus.gagal;
    }

    // Foto profil harus dihapus SEBELUM akun: aturan Storage mensyaratkan
    // `request.auth`, jadi setelah `user.delete()` file di cloud tidak bisa
    // dihapus lagi dan akan menjadi orphan. Foto lokal ikut dibersihkan di sini.
    try {
      await FotoProfilService.hapus(uid);
    } catch (e, st) {
      // Kegagalan membersihkan foto tidak membatalkan penghapusan akun.
      debugPrint('hapus foto profil gagal: $e\n$st');
    }

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      debugPrint('hapus akun ditolak Firebase: ${e.code}');
      return e.code == 'requires-recent-login'
          ? HasilHapus.perluMasukUlang
          : HasilHapus.gagal;
    } catch (e, st) {
      debugPrint('hapus akun gagal: $e\n$st');
      return HasilHapus.gagal;
    }

    // Akun sudah tidak ada. Sesi dibersihkan lebih dulu supaya tidak ada
    // panggilan sinkronisasi yang berjalan di belakang layar dan menuliskan
    // data lagi ke UID yang sudah dihapus.
    await _auth.keluar();

    try {
      await _bacaan.deleteAllSyncedData();
      await _sholat.deleteAllLogs();
      await _bersihkanPrefsSinkronisasi();
    } catch (e, st) {
      // Kegagalan di sini tidak membatalkan penghapusan akun: akun dan data
      // server sudah hilang, dan sisa di perangkat akan hilang begitu pengguna
      // menghapus data aplikasi. Dicatat supaya bisa ditelusuri.
      debugPrint('penghapusan data lokal gagal: $e\n$st');
    }

    return HasilHapus.berhasil;
  }

  Future<void> _hapusKoleksi(
    fs.CollectionReference<Map<String, dynamic>> col,
  ) async {
    // Dokumen diambil per halaman karena satu pengguna bisa memiliki ribuan
    // entri riwayat bacaan. `get()` tanpa batas akan menarik semuanya sekaligus
    // dan boros kuota baca.
    while (true) {
      final snapshot = await col.limit(400).get();
      if (snapshot.docs.isEmpty) return;

      final batch = _fs.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Kalau jumlah dokumen kurang dari batas halaman, seluruh koleksi sudah
      // habis dan loop berikutnya akan mengembalikan kosong.
      if (snapshot.docs.length < 400) return;
    }
  }

  Future<void> _bersihkanPrefsSinkronisasi() async {
    final prefs = await SharedPreferences.getInstance();
    for (final kunci in prefs.getKeys().toList()) {
      if (kunci.startsWith(_kIdTersinkron) ||
          kunci.startsWith('foto_profil_')) {
        await prefs.remove(kunci);
      }
    }
    await prefs.remove('sync_terakhir');
  }
}
