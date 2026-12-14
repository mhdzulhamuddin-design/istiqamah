import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Foto profil disimpan di dua tempat:
///
///  * lokal (direktori dokumen + SharedPreferences) supaya langsung tampil dan
///    tetap bisa dipakai offline;
///  * Firebase Storage + `photoURL` di profil Auth supaya tersinkron ke HP lain.
///
/// Kalau Storage gagal (offline/aturan belum dipasang), foto lokal tetap
/// dipakai dan kegagalannya hanya dicatat di log — aplikasi tetap offline-first.
class FotoProfilService {
  FotoProfilService._();

  static final FotoProfilService instance = FotoProfilService._();

  /// Berubah setiap kali foto dipilih/dihapus supaya avatar di Beranda dan di
  /// kartu akun ikut terbangun tanpa menunggu hot restart.
  static final ValueNotifier<int> versi = ValueNotifier<int>(0);

  static final Map<String, String?> _cache = <String, String?>{};

  static String _kunci(String uid) => 'foto_profil_$uid';

  static String _pathStorage(String uid) => 'profile_photos/$uid.jpg';

  static User? get _pengguna {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  static FirebaseStorage? get _storage {
    try {
      return FirebaseStorage.instance;
    } catch (_) {
      return null;
    }
  }

  /// Path foto yang sudah termuat, atau null kalau belum ada.
  static String? pathUntuk(String uid) => _cache[uid];

  /// Muat path dari SharedPreferences sekali saat aplikasi/akun siap.
  static Future<void> muat(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString(_kunci(uid));
      if (path != null && !File(path).existsSync()) {
        await prefs.remove(_kunci(uid));
        _cache[uid] = null;
      } else {
        _cache[uid] = path;
      }
      versi.value++;
    } catch (e) {
      debugPrint('FotoProfil GAGAL muat: $e');
    }
  }

  /// Buka galeri atau kamera. Mengembalikan path sementara untuk pratinjau;
  /// belum disimpan permanen sampai pemanggil memanggil [simpan].
  static Future<String?> pilih({required bool dariKamera}) async {
    try {
      final hasil = await ImagePicker().pickImage(
        source: dariKamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 85,
      );
      return hasil?.path;
    } catch (e) {
      debugPrint('FotoProfil GAGAL pilih gambar: $e');
      return null;
    }
  }

  /// Salin hasil picker ke lokasi permanen, lalu unggah ke Storage dan simpan
  /// URL-nya sebagai `photoURL` profil Auth.
  static Future<void> simpan(String uid, String pathSementara) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dir = await getApplicationDocumentsDirectory();
      final tujuan = File('${dir.path}/foto_profil_$uid.jpg');
      final bytes = await File(pathSementara).readAsBytes();
      await tujuan.writeAsBytes(bytes, flush: true);
      await prefs.setString(_kunci(uid), tujuan.path);
      _cache[uid] = tujuan.path;
      versi.value++;

      await _unggah(uid, bytes);
    } catch (e) {
      debugPrint('FotoProfil GAGAL simpan lokal: $e');
      rethrow;
    }
  }

  static Future<void> _unggah(String uid, Uint8List bytes) async {
    final storage = _storage;
    if (storage == null) {
      debugPrint('FotoProfil: Storage belum tersedia, foto tetap lokal.');
      return;
    }
    try {
      final referensi = storage.ref().child(_pathStorage(uid));
      await referensi.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await referensi.getDownloadURL();
      final pengguna = _pengguna;
      if (pengguna != null) {
        await pengguna.updatePhotoURL(url);
        await pengguna.reload();
      }
      debugPrint('FotoProfil: berhasil tersinkron ke Storage.');
    } catch (e) {
      // Offline / aturan Storage belum diizinkan. Foto lokal tetap dipakai.
      debugPrint('FotoProfil GAGAL sinkron Storage: $e');
    }
  }

  /// Hapus foto profil pengguna ini, lokal maupun di cloud.
  static Future<void> hapus(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lama = _cache[uid] ?? prefs.getString(_kunci(uid));
      if (lama != null) {
        final file = File(lama);
        if (file.existsSync()) await file.delete();
      }
      await prefs.remove(_kunci(uid));
      _cache[uid] = null;
      versi.value++;
    } catch (e) {
      debugPrint('FotoProfil GAGAL hapus lokal: $e');
    }

    try {
      await _storage?.ref().child(_pathStorage(uid)).delete();
      final pengguna = _pengguna;
      if (pengguna != null) {
        await pengguna.updatePhotoURL(null);
        await pengguna.reload();
      }
    } catch (e) {
      debugPrint('FotoProfil GAGAL hapus di Storage: $e');
    }
  }
}
