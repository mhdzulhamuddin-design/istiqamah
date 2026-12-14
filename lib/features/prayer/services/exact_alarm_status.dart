import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import 'prayer_notification_service.dart';

/// Memeriksa apakah perangkat mengizinkan alarm tepat waktu, lalu
/// mengarahkan pengguna ke halaman setelan bila tidak.
///
/// Kenapa ini perlu

///
/// UKURAN PADA PERANGKAS SAMSUNG SM-A546E, ANDROID 16, 2 OKTOBER 2026:
///
///   USE_EXACT_ALARM: granted=true
///   exactAllowReason=policy_permission
///   whenElapsed == maxWhenElapsed   (tidak ada jendela tunda)
///
/// Jadi alarm yang terdaftar sudah TEPAT WAKTU dan TIDAK dikelompokkan.
/// Hipotesis awal bahwa mode "tidak tepat waktu" adalah penyebab notifikasi
/// adzan yang tidak muncul sudah DIBATALKAN oleh pengukuran ini.
///
/// Klasifikasi ini tetap berguna, bukan karena itu penyebabnya, tapi karena
/// status izin alarm tidak pernah ditampilkan di mana pun. Untuk pengguna
/// yang masalahnya lain, layar ini tetap menunjukkan bagian yang perlu
/// lebih dulu, dan menyingkirkan satu penyebab tanpa perlu menebak.
///
/// Untuk memastikan apakah adzan benar-benar terjadwal, cara yang bisa
/// diandalkan bukan membaca `dumpsys alarm`: output itu tidak memuat
/// requestCode, jadi alarm adzan (id 1 sampai 5) tidak bisa dibedakan dari
/// alarm pengingat (id 500 ke atas). Cara yang benar adalah menghitung alarm
/// sebelum dan sesudah toggle adzan di aplikasi.
class ExactAlarmStatus {
  /// Judul untuk bagian peringatan di halaman pengaturan.
  static const String judulPeringatan = 'Notifikasi bisa terlambat';

  /// Status saat ini. true bila perangkat mengizinkan alarm tepat waktu.
  static Future<bool> status() =>
      PrayerNotificationService.canScheduleExactAlarms();

  /// Membuka halaman setelan aplikasi di HP.
  ///
  /// Android tidak menyediakan cara melompat langsung ke halaman
  /// "Alarm & pengingat" yang spesifik, jadi pengguna harus memilih satu
  /// ketukan lagi dari sana.
  static Future<bool> bukaSetelanAplikasi() => openAppSettings();

  /// Pesan yang menjelaskan akibat dan cara memperbaikinya.
  ///
  /// Ditulis untuk dibaca orang awam, bukan memakai istilah teknis. Menyebut
  /// "batching" atau "Doze" hanya membuat pengguna bingung tanpa mengubah apa
  /// yang harus mereka lakukan.
  static String pesanPeringatan() =>
      'Notifikasi sholat bisa terlambat sampai satu jam. '
      'Penyebabnya: izin "Alarm dan pengingat" belum diaktifkan.\n\n'
      'Tekan tombol di bawah, lalu aktifkan "Alarm dan pengingat".';

  /// Menjalankan pemeriksaan lalu mencatat hasilnya ke log.
  ///
  /// Dipakai saat aplikasi dibuka supaya kasus ini bisa dibuktikan dari logcat
  /// tanpa harus menebak. Kegagalan diam-diam adalah yang paling sulit
  /// dilacak, jadi setidaknya harus meninggalkan jejak.
  static Future<void> periksaDanCatat() async {
    try {
      final boleh = await status();
      if (!boleh) {
        debugPrint(
          '[Istiqamah] Izin alarm tepat waktu TIDAK diizinkan. Notifikasi '
          'sholat akan dijadwalkan dalam mode tidak-tepat-waktu dan bisa '
          'terlambat sampai satu jam, terutama saat aplikasi ditutup.',
        );
      }
    } catch (e) {
      debugPrint('[Istiqamah] Gagal memeriksa izin alarm: $e');
    }
  }
}
