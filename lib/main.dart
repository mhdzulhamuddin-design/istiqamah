import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'app/app.dart';
import 'core/quran_data.dart';
import 'core/settings_provider.dart';
import 'features/prayer/providers/prayer_provider.dart';
import 'features/prayer/services/exact_alarm_status.dart';
import 'features/prayer/services/prayer_notification_service.dart';
import 'features/activity/activity_service.dart';
import 'features/activity/check_in_service.dart';
import 'features/activity/star_service.dart';
import 'features/ads/konfigurasi_iklan.dart';
import 'features/ads/layanan_app_open.dart';
import 'features/ads/layanan_interstisial.dart';
import 'features/notifications/pemberitahuan_service.dart';
import 'features/widget/widget_shalat_service.dart';
import 'features/widget/widget_ibadah_service.dart';

/// Muat ulang check-in dan bintang milik akun aktif.
///
/// Kalau belum ada akun, kedua service akan mengosongkan datanya.
Future<void> _muatDataAkun() async {
  await CheckInService.instance.muat();
  await StarService.instance.muat();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // SDK Iklan AdMob diinisialisasi di sini, sebelum runApp.
  //
  // WAJIB dipanggil sekali sebelum AdWidget dipasang. Kalau tidak, plugin
  // melempar "The Google Mobile Ads SDK was initialized incorrectly" dan
  // setiap permintaan iklan gagal tanpa penjelasan.
  //
  // Kegagalan sengaja tidak memblokir aplikasi: iklan adalah pelengkap, dan
  // perangkat tanpa Google Play Services (mis. emulator tanpa GApps) selalu
  // gagal memuat iklan. Itu bukan alasan aplikasi berhenti bekerja.
  if (!KonfigurasiIklan.diaktifkan) {
    // PengaturAppOpen tidak dipasang saat debug, jadi tidak ada yang menandai
    // fase iklan selesai. Tanpa ini splash menunggu selamanya dan aplikasi
    // terlihat seperti tidak bisa dibuka.
    LayananAppOpen.tandaiFaseIklanSelesai();
  } else {
    try {
      await MobileAds.instance.initialize();
      // Muat interstitial sejak awal supaya siap saat dibutuhkan. Tanpa ini
      // LayananInterstisial tidak pernah dipanggil dan iklannya tidak muncul.
      unawaited(LayananInterstisial.instance.muat());
    } catch (e) {
      debugPrint('AdMob tidak dapat diinisialisasi: $e');
    }
  }
  // Firebase diinisialisasi di sini, sebelum runApp, supaya status masuk
  // sudah diketahui saat halaman pertama dibangun.
  //
  // Kegagalan sengaja tidak memblokir aplikasi. Aplikasi ini offline-first:
  // tanpa Firebase pengguna tetap bisa membaca Al-Qur'an, melihat jadwal,
  // dan memakai semua fitur lokal. Yang tidak jalan hanya sinkronisasi.
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase tidak dapat diinisialisasi: $e');
  }
  // Pemutar murottal: putar latar belakang + notifikasi media Android
  // (wajib dipanggil sebelum AudioPlayer pertama dibuat).
  await JustAudioBackground.init(
    androidNotificationChannelId: 'app.istiqamah.audio',
    androidNotificationChannelName: 'Murottal',
    androidNotificationChannelDescription:
        'Kontrol pemutar murottal Al-Qur\'an',
    androidNotificationOngoing: true,
    notificationColor: const Color(0xFF00695C),
  );
  await initializeDateFormatting('id_ID', null);
  await QuranData.load();
  await SettingsProvider().loadAll();
  // Kotak masuk pemberitahuan dimuat sebelum UI tampil supaya lencana di
  // beranda sudah menunjukkan jumlah yang benar sejak frame pertama.
  await PemberitahuanService.instance.muat();
  // Google Sign-In diinisialisasi sekali di sini. Plugin 7.x menyimpan state
  // login Google pada satu instance, jadi initialize cukup dipanggil sekali.
  // Memanggil ulang akan membuang state login Google yang sudah ada.
  try {
    await GoogleSignIn.instance.initialize();
  } catch (e) {
    debugPrint('Google Sign-In tidak dapat diinisialisasi: $e');
  }
  themeModeProvider.value =
      SettingsProvider().darkMode.value ? ThemeMode.dark : ThemeMode.light;
  // Muat progres sholat hari ini (offline).
  prayerProvider.loadToday();
  prayerProvider.addListener(_perbaruiWidgetShalat);
  // Muat angka aktivitas ibadah hari ini (offline).
  ActivityService.init();
  await _muatDataAkun();
  // Data check-in dan bintang mengikuti akun yang sedang masuk.
  FirebaseAuth.instance.authStateChanges().listen((_) {
    unawaited(_muatDataAkun());
  });
  // Beri waktu bagi jadwal untuk selesai dimuat, lalu isi widget.
  unawaited(
    Future<void>.delayed(
      const Duration(seconds: 2),
      _perbaruiWidget,
    ),
  );
  // Tulis pengaturan yang masih tertunda (mis. ukuran font yang baru
  // digeser) sebelum aplikasi ditutup/di-kill oleh sistem.
  WidgetsBinding.instance.addObserver(_SettingsFlushOnPause());
  // Jendela aplikasi baru digambar setelah semua yang di atas selesai. Kalau
  // permintaan izin diletakkan sebelum runApp, layar kosong tetap tampil
  // selama dialog sistem terbuka, padahal aplikasinya sebenarnya sudah siap.
  runApp(const ProviderScope(child: IstiqamahApp()));

  // Permintaan izin & penjadwalan notifikasi dijalankan setelah UI tampil,
  // supaya pengguna tidak menunggu layar putih yang tidak ada isinya.
  await _requestNotificationPermission();
  await _startPrayerNotifications();
}

/// Aktifkan notifikasi waktu shalat, pengingat, dan ayat Al-Qur'an harian.
///
/// Kegagalan tidak lagi ditelan diam-diam: dulu `catchError((_) {})` membuat
/// pengguna tetap melihat notifikasi tidak berbunyi tanpa satu pun penjelasan.
Future<void> _startPrayerNotifications() async {
  try {
    await PrayerNotificationService.init();
    await PrayerNotificationService.rescheduleAll();
    await PrayerNotificationService.scheduleAyatHarian();
    // Catat status izin alarm tepat waktu ke log. Kegagalan diam-diam
    // adalah yang paling sulit dilacak, jadi harus meninggalkan jejak.
    await ExactAlarmStatus.periksaDanCatat();
  } catch (e, st) {
    debugPrint('Penjadwalan notifikasi gagal: $e\n$st');
  }
}

/// Perbarui widget setiap jadwal shalat selesai dimuat/diperbarui.
void _perbaruiWidgetShalat() {
  unawaited(_perbaruiWidget());
}

/// Tulis data ke kedua widget: sholat berikutnya dan ibadah hari ini.
Future<void> _perbaruiWidget() async {
  await WidgetShalatService.perbarui();
  await WidgetIbadahService.perbarui();
}

/// Memastikan perubahan pengaturan yang di-debounce sempat tersimpan saat
/// aplikasi dijeda, sehingga ukuran font dan tema tidak kembali default.
///
/// Utamanya dipicu oleh tombol Home dan saat aplikasi ditutup dari Recent.
class _SettingsFlushOnPause extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      SettingsProvider().flushPendingWrites();
    }
  }
}

Future<void> _requestNotificationPermission() async {
  if (await Permission.notification.isDenied) {
    final status = await Permission.notification.request();
    if (!status.isGranted) {
      debugPrint('Izin notifikasi ditolak pengguna.');
    }
  }
  // Izin exact alarm untuk notifikasi tepat waktu.
  //
  // Kalau statusnya permanen ditolak, `request()` lagi tidak akan menampilkan
  // apa pun di Android, jadi pengguna perlu diarahkan ke Pengaturan. Kalau
  // tidak, notifikasi shalat diam-diam tidak pernah dijadwalkan tepat waktu.
  if (await Permission.scheduleExactAlarm.isDenied) {
    if (await Permission.scheduleExactAlarm.isPermanentlyDenied) {
      debugPrint(
        'Izin exact alarm ditolak permanen; adzan mungkin terlambat. '
        'Aktifkan lewat Pengaturan >Aplikasi >Izin.',
      );
    } else {
      await Permission.scheduleExactAlarm.request();
    }
  }
}
