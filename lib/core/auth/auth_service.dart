import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Lapisan tipis di atas [FirebaseAuth].
///
/// Sengaja tidak memakai plugin auth langsung dari layar: seluruh panggilan
/// FirebaseAuth terpusat di sini supaya layar hanya melihat operasi
/// "masuk/daftar/keluar" tanpa peduli cara kerja Firebase. Itu juga yang
/// membuat layar bisa diuji tanpa koneksi internet.
///
/// Aplikasi ini offline-first: tidak ada data yang *harus* online untuk
/// dipakai. Autentikasi hanya diperlukan untuk sinkronisasi, jadi kegagalan
/// jaringan tidak boleh membuat aplikasi tidak bisa dipakai.
class AuthService {
  // Firebase sengaja tidak diakses lewat [FirebaseAuth.instance] saat
  // konstruksi. `main()` menelan kegagalan Firebase.initializeApp() supaya
  // aplikasi tetap bisa dipakai offline; kalau instance dipaksa di sini,
  // kegagalan itu justru meruntuhkan seluruh UI di frame pertama.
  AuthService([FirebaseAuth? auth])
      : _auth =
            auth ?? (Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null);

  final FirebaseAuth? _auth;

  FirebaseAuth get _authOrThrow {
    final auth = _auth;
    if (auth != null) return auth;
    throw StateError(
      'Firebase tidak tersedia; fitur online tidak dapat dipakai.',
    );
  }

  /// Pengguna yang sedang masuk, atau null kalau belum.
  User? get currentUser => _auth?.currentUser;

  /// Berubah setiap kali status masuk/keluar berubah. Layar dan penjaga
  /// rute keduanya mendengarkan stream ini, jadi tidak ada tombol yang
  /// tertinggal menampilkan keadaan basi.
  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? Stream<User?>.value(null);

  /// Pengguna terbaru, termasuk perubahan profil seperti nama dan foto.
  ///
  /// [authStateChanges] hanya memancarkan saat masuk atau keluar. Setelah
  /// [ubahNama] dipanggil, objek [User] di dalamnya masih berisi nama lama,
  /// jadi sapaan beranda dan kartu akun akan tetap menampilkan nama lama
  /// sampai aplikasi dimulai ulang. `userChanges()` adalah superset yang juga
  /// memancarkan saat profil diperbarui, dan dipakai oleh
  /// `profilUserProvider` untuk menampilkan nama yang langsung berubah.
  ///
  /// Stream ini sengaja tidak menggantikan [authStateChanges]: pendengar di
  /// `app.dart` menjalankan sinkronisasi setiap kali menerima pengguna, jadi
  /// memakai stream yang lebih lebar di sana akan memicu sinkronisasi pada
  /// setiap penyegaran token.
  Stream<User?> get userChanges =>
      _auth?.userChanges() ?? Stream<User?>.value(null);

  /// Email pengguna yang sedang masuk, dipakai sebagai kunci dokumen
  /// Firestore. Null kalau belum masuk.
  String? get uid => _auth?.currentUser?.uid;

  Future<UserCredential> masuk(String email, String kataSandi) => _authOrThrow
      .signInWithEmailAndPassword(email: email, password: kataSandi);

  Future<UserCredential> daftar(String email, String kataSandi) => _authOrThrow
      .createUserWithEmailAndPassword(email: email, password: kataSandi);

  /// Kirim tautan reset kata sandi ke [email].
  ///
  /// Firebase tidak pernah mengirim kata sandi baru. Yang dikirim adalah
  /// tautan sekali pakai; pengguna menggantinya lewat halaman web Firebase,
  /// yang tampil dalam bahasa pilihan perangkat.
  ///
  /// Kegagalan sengaja **tidak** dilempar ke layar untuk kasus "email tidak
  /// terdaftar". Kalau pesan itu ditampilkan, orang bisa memakai halaman ini
  /// untuk memeriksa email mana saja yang punya akun di aplikasi. Karena itu
  /// pemanggil selalu menampilkan pesan berhasil apa pun hasilnya.
  Future<void> kirimTautanResetSandi(String email) =>
      _authOrThrow.sendPasswordResetEmail(email: email);

  /// Masuk memakai akun Google.
  ///
  /// Dua tahap: Google dulu untuk mendapat token, lalu token itu ditukar
  /// menjadi sesi Firebase. Plugin [GoogleSignIn] sudah diinisialisasi sekali
  /// saat aplikasi mulai, jadi di sini cukup memanggil [authenticate].
  ///
  /// Mengembalikan `null` jika pengguna membatalkan pemilihan akun. Jika
  /// Google tidak dikonfigurasi atau tidak menemukan akun yang valid,
  /// melempar galat dengan pesan yang bisa ditampilkan langsung ke pengguna.
  Future<UserCredential?> masukDenganGoogle() async {
    try {
      final hasil = await GoogleSignIn.instance.authenticate();

      final idToken = hasil.authentication.idToken;
      if (idToken == null) {
        // Tanpa idToken, kredensial yang dikirim ke Firebase pasti ditolak.
        // Ini biasanya karena Google Sign-In belum diaktifkan di Firebase
        // Console atau SHA-1 fingerprint belum terdaftar.
        throw StateError(
          'google-sign-in-not-configured: Google Sign-In belum dikonfigurasi '
          'di aplikasi ini. Pastikan Google Sign-In aktif di Firebase Console '
          'dan SHA-1 fingerprint sudah terdaftar.',
        );
      }

      debugPrint('auth_service: masuk Google berhasil, uid=${hasil.id}');

      // Di google_sign_in 7.x, [GoogleSignInAuthentication] hanya memuat idToken.
      // Access token diambil terpisah lewat [authorizationClient], dan untuk
      // masuk ke Firebase idToken saja sudah cukup.
      final kredensial = GoogleAuthProvider.credential(idToken: idToken);
      return _authOrThrow.signInWithCredential(kredensial);
    } on StateError {
      rethrow;
    } catch (e) {
      // Galat dari GoogleSignIn (mis. jaringan, akun tidak valid, dll).
      // Tambahkan konteks supaya pesanGalatAuth bisa memberikan pesan yang
      // lebih spesifik.
      debugPrint('auth_service: Google Sign-In gagal: $e');
      rethrow;
    }
  }

  /// Ganti nama tampak pengguna.
  ///
  /// Nama disimpan di profil FirebaseAuth, bukan di Firestore, supaya langsung
  /// dipakai sapaan beranda dan kartu akun tanpa penulisan data tambahan.
  Future<void> ubahNama(String nama) async {
    final user = _authOrThrow.currentUser;
    if (user == null) {
      throw StateError('Tidak ada akun yang sedang masuk.');
    }
    await user.updateDisplayName(nama.trim());
    await user.reload();
  }

  /// Ganti kata sandi akun email.
  ///
  /// Firebase mewajibkan login yang masih segar sebelum mengubah kata sandi.
  /// Kata sandi lama dipakai untuk `reauthenticateWithCredential` supaya
  /// permintaan tidak ditolak dengan `requires-recent-login`.
  Future<void> ubahKataSandi({
    required String kataSandiSaatIni,
    required String kataSandiBaru,
  }) async {
    final user = _authOrThrow.currentUser;
    if (user == null) {
      throw StateError('Tidak ada akun yang sedang masuk.');
    }
    final email = user.email;
    if (email == null || email.isEmpty) {
      throw StateError(
          'Akun ini tidak memiliki email untuk mengganti kata sandi.');
    }
    final kredensial = EmailAuthProvider.credential(
      email: email,
      password: kataSandiSaatIni,
    );
    await user.reauthenticateWithCredential(kredensial);
    await user.updatePassword(kataSandiBaru);
  }

  /// True kalau akun sedang masuk memakai email + kata sandi (bukan Google).
  bool get punyaKataSandi =>
      _auth?.currentUser?.providerData.any(
        (p) => p.providerId == 'password',
      ) ??
      false;

  /// Keluar dari akun. Data lokal sengaja **tidak** dihapus: pengguna bisa
  /// masuk lagi dengan akun lain di perangkat yang sama, dan data milik
  /// akun sebelumnya tetap ada di Firestore.
  Future<void> keluar() => _authOrThrow.signOut();
}
