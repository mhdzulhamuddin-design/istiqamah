import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Foto profil yang dipilih pengguna disimpan **hanya di perangkat**.
///
/// Tidak ada unggahan ke Firebase Storage: proyek memakai paket Spark yang
/// tidak menyediakan Storage, dan data foto tidak perlu keluar dari perangkat
/// untuk membaca Al-Qur'an atau mencatat ibadah.
class FotoProfilService {
  FotoProfilService._();

  static final FotoProfilService instance = FotoProfilService._();

  /// Berubah setiap kali foto dipilih/dihapus supaya avatar di Beranda dan di
  /// kartu akun ikut terbangun tanpa menunggu hot restart.
  static final ValueNotifier<int> versi = ValueNotifier<int>(0);

  static final Map<String, String?> _cache = <String, String?>{};

  static String _kunci(String uid) => 'foto_profil_$uid';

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

  /// Salin hasil picker ke direktori dokumen aplikasi. Foto tidak diunggah.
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
    } catch (e) {
      debugPrint('FotoProfil GAGAL simpan: $e');
      rethrow;
    }
  }

  /// Hapus foto lokal pengguna ini.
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
      debugPrint('FotoProfil GAGAL hapus: $e');
    }
  }
}
