import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_service.dart';

/// Satu-satunya sumber [AuthService] di seluruh aplikasi.
///
/// Dibuat sebagai provider biasa (bukan autoDispose) karena FirebaseAuth
/// menyimpan sesi di perangkat: selama aplikasi hidup, instance yang sama
/// harus dipakai terus.
final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(),
);

/// Status masuk yang bisa didengarkan.
///
/// Nilainya `AsyncLoading` sampai Firebase menjawab, lalu `AsyncData` berisi
/// [User] (sudah masuk) atau `AsyncData(null)` (belum masuk). Layar cukup
/// membaca provider ini; tidak ada setState manual yang bisa lupa dipanggil.
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).authStateChanges,
);

/// Data pengguna yang ikut berubah saat profilnya diubah.
///
/// Dipisah dari [authStateProvider] karena stream status masuk sengaja
/// dipakai penjaga rute dan pemicu sinkronisasi; keduanya tidak boleh ikut
/// berjalan setiap kali pengguna mengganti nama. Layar yang menampilkan
/// nama—sapaan beranda dan kartu akun—mendengarkan provider ini sebagai
/// gantinya.
final profilUserProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).userChanges,
);

/// true kalau ada pengguna yang sedang masuk.
///
/// Dipakai penjaga rute. Dibuat terpisah dari [authStateProvider] supaya
/// widget yang hanya butuh boolean tidak ikut membangun ulang saat objek
/// [User] berubah isinya.
final sudahMasukProvider = Provider<bool>(
  (ref) => ref.watch(authStateProvider).valueOrNull != null,
);
