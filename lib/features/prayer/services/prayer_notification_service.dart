import 'dart:convert';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/quran_repository.dart';
import '../data/prayer_api_config.dart';
import '../models/prayer_log.dart';

/// Penjadwalan notifikasi waktu shalat + adzan & pengingat sholat.
///
/// Perbaikan penting dibanding versi lama:
/// 1. Channel ID diganti ke `prayer_adzan_v2` / `prayer_reminder_v2` karena
///    Android MENGUNCI konfigurasi channel (suara, importance) saat pertama
///    dibuat — mengganti suara di kode tidak berpengaruh selama channel lama
///    masih ada. Channel lama dihapus saat [init].
/// 2. Zona waktu lokal diset eksplisit ke Asia/Jakarta (sebelumnya tz.local
///    = UTC sehingga jadwal meleset 7 jam).
/// 3. Kunci preferensi diseragamkan ke `prayer_notifications`.
/// 4. Izin POST_NOTIFICATIONS & SCHEDULE_EXACT_ALARM diminta eksplisit.
class PrayerNotificationService {
  PrayerNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Akses plugin untuk kebutuhan debug / izin dari UI.
  static FlutterLocalNotificationsPlugin get plugin => _plugin;

  static bool _initialized = false;

  /// ID notifikasi waktu shalat: 1..5 (Subuh..Isya).
  /// ID pengingat dimulai dari 500 agar tidak bentrok.
  /// ID snooze/test di 1000+ agar tidak menimpa jadwal harian.
  static const int _adzanIdBase = 1;
  static const int _reminderIdBase = 500;
  static const int _reminderIdCount = 20; // 5 sholat x (sebelum + sesudah)
  static const int _snoozeIdBase = 1000;

  // Channel lama (wajib dihapus agar suara adzan benar-benar dipakai).
  static const String _legacyAdzanChannel = 'prayer_times';
  static const String _legacyReminderChannel = 'prayer_reminders';

  /// Channel versi 2 ikut diperlakukan sebagai lama.
  ///
  /// Alasannya: Android **tidak pernah mengubah** suara, importance, dan
  /// pola getar pada channel yang sudah ada. `createNotificationChannel` tetap
  /// dipanggil setiap aplikasi dibuka, tetapi untuk channel yang sudah ada
  /// permintaannya diabaikan begitu saja. Akibatnya channel yang sudah pernah
  /// dibuat dengan konfigurasi kosong ikut dipertahankan: notifikasi muncul
  /// tapi **tidak berbunyi sama sekali**.
  ///
  /// Buktinya bisa dilihat di `dumpsys notification`: channel menyimpan
  /// `mVibrationPattern=null` padahal kode meminta `[0, 500, 200, 500]`.
  ///
  /// Satu-satunya cara yang diizinkan Android untuk memperbarui suara adalah
  /// memakai ID channel yang baru.
  static const String _legacyAdzanChannelV2 = 'prayer_adzan_v2';
  static const String _legacyReminderChannelV2 = 'prayer_reminder_v2';
  static const String _legacyAdzanChannelV3 = 'prayer_adzan_v3';
  static const String _legacyReminderChannelV3 = 'prayer_reminder_v3';

  // Channel aktif.
  static const String adzanChannelId = 'prayer_adzan_v4';
  static const String reminderChannelId = 'prayer_reminder_v4';
  static const String ayatChannelId = 'quran_ayat_v1';

  /// ID notifikasi ayat sengaja jauh dari ID shalat (1..5), pengingat
  /// (500..519), dan snooze (1000+).
  static const int _ayatIdPagi = 2000;
  static const int _ayatIdMalam = 2001;

  static const String _kunciAyatHarian = 'ayat_harian_aktif';
  static const int _jamPagi = 7;
  static const int _jamMalam = 20;

  /// Dua belas ayat pendek yang dibagi bergilir: pagi mengambil indeks
  /// berdasarkan hari dalam tahun, malam mengambil indeks yang berlawanan.
  static const List<(int surah, int ayah)> _ayatSumber = <(int, int)>[
    (1, 1),
    (2, 152),
    (3, 190),
    (13, 28),
    (20, 25),
    (24, 35),
    (27, 62),
    (31, 17),
    (39, 53),
    (55, 55),
    (58, 11),
    (67, 2),
  ];

  static final NotificationDetails _adzanDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      adzanChannelId,
      'Adzan Waktu Shalat',
      channelDescription: 'Notifikasi adzan setiap masuk waktu shalat',
      importance: Importance.max,
      priority: Priority.max,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('adzan'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
      icon: '@mipmap/ic_launcher',
      // NOTE: jangan pakai largeIcon DrawableResourceAndroidBitmap di sini —
      // 'ic_launcher' hanya ada di mipmap-*, bukan drawable, sehingga
      // penjadwalan notifikasi gagal dengan invalid_large_icon.
      showWhen: true,
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'mark_done',
          'Sudah Sholat',
          showsUserInterface: true,
          cancelNotification: true,
        ),
        const AndroidNotificationAction(
          'snooze',
          'Tunda 5 Menit',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    ),
  );

  static final NotificationDetails _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      reminderChannelId,
      'Pengingat Sholat',
      channelDescription: 'Pengingat sebelum dan setelah waktu shalat',
      importance: Importance.high,
      priority: Priority.high,
      fullScreenIntent: false,
      playSound: true,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 300, 100, 300]),
      icon: '@mipmap/ic_launcher',
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'mark_done',
          'Sudah Sholat',
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ],
    ),
  );

  /// Konfirmasi sholat: 60 menit setelah waktu sholat, menanyakan apakah
  /// sholat sudah ditunaikan. ID 700..704 sengaja jauh dari adzan (1..5),
  /// pengingat (500..519), tunda (1000+), dan ayat (2000+).
  static const String checkInChannelId = 'prayer_checkin_v1';
  static const int _checkInIdBase = 700;
  static const int _checkInDelayMinutes = 60;

  static final NotificationDetails _checkInDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      checkInChannelId,
      'Konfirmasi Sholat',
      channelDescription:
          'Pertanyaan apakah sholat sudah ditunaikan, 60 menit setelah waktu',
      importance: Importance.high,
      priority: Priority.high,
      fullScreenIntent: false,
      playSound: true,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 300, 100, 300]),
      icon: '@mipmap/ic_launcher',
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'mark_done',
          'Sudah, Tandai',
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ],
    ),
  );

  /// Zona yang dipakai Aladhan untuk lokasi terpilih. Disimpan supaya
  /// penjadwal tidak perlu menebak dari zona waktu perangkat.
  static const String _kunciZona = 'prayer_timezone';
  static String? _zonaAktif;

  /// Set `tz.local` mengikuti zona waktu **lokasi yang dipilih**, bukan zona
  /// perangkat.
  ///
  /// Jadwal Aladhan sudah diambil dengan zona koordinat yang sama. Kalau
  /// alarm memakai offset perangkat, pengguna di WIB yang memilih Makassar
  /// (WITA) akan mendengar adzan satu jam lebih awal. Di Papua bisa dua jam.
  /// Zona dari API lebih diutamakan; kalau belum ada, diturunkan dari
  /// koordinat tersimpan.
  static Future<void> terapkanZonaWaktuLokasi() async {
    tz_data.initializeTimeZones();
    final prefs = await SharedPreferences.getInstance();
    var nama = prefs.getString(_kunciZona);
    if (nama == null || nama.isEmpty) {
      final lat = prefs.getDouble('prayer_lat') ?? -6.2088;
      final lng = prefs.getDouble('prayer_lng') ?? 106.8456;
      nama = PrayerApiConfig.timezoneUntukKoordinat(lat, lng);
      await prefs.setString(_kunciZona, nama);
    }
    if (nama == _zonaAktif && tz.local.name == nama) return;
    if (_trySetLocalLocation(nama)) {
      _zonaAktif = nama;
    }
  }

  /// Simpan zona yang dikembalikan Aladhan dan terapkan segera.
  static Future<void> simpanZonaDariApi(String? zona) async {
    if (zona == null || zona.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunciZona, zona);
    _zonaAktif = null;
    await terapkanZonaWaktuLokasi();
  }

  /// Hapus zona tersimpan setelah lokasi berubah supaya dihitung ulang.
  static Future<void> lupaZonaTersimpan() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciZona);
    _zonaAktif = null;
  }

  static bool _trySetLocalLocation(String name) {
    try {
      tz.setLocalLocation(tz.getLocation(name));
      debugPrint('Zona waktu notifikasi: $name');
      return true;
    } catch (e) {
      // Jangan tandai zona sebagai "sudah dipakai" kalau gagal. Kalau tidak,
      // tz.local tetap UTC selamanya dan seluruh adzan bergeser sesuai offset
      // UTC (7 jam di Indonesia) tanpa ada peringatan lagi.
      debugPrint('Gagal memakai zona waktu $name: $e');
      return false;
    }
  }

  /// Siapkan plugin + zona waktu + channel notifikasi.
  /// Aman dipanggil berkali-kali.
  static Future<void> init() async {
    await terapkanZonaWaktuLokasi();

    if (!_initialized) {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        const InitializationSettings(android: androidSettings),
        onDidReceiveNotificationResponse: _onNotificationAction,
        onDidReceiveBackgroundNotificationResponse: _onBackgroundAction,
      );
      _initialized = true;
    }

    // Hapus channel lama agar konfigurasi suara baru dipakai sistem.
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.deleteNotificationChannel(_legacyAdzanChannel);
      await android?.deleteNotificationChannel(_legacyReminderChannel);
      await android?.deleteNotificationChannel(_legacyAdzanChannelV2);
      await android?.deleteNotificationChannel(_legacyReminderChannelV2);
      await android?.deleteNotificationChannel(_legacyAdzanChannelV3);
      await android?.deleteNotificationChannel(_legacyReminderChannelV3);
      // Buat channel dengan ID BARU. Channel dengan ID sama tidak akan
      // diperbarui oleh Android, sehingga suara tidak akan pernah terpakai.
      // Buat ulang channel aktif dengan suara adzan.
      //
      // `audioAttributesUsage` sengaja memakai [AudioAttributesUsage.alarm]
      // agar suara tetap terdengar walau HP dalam mode getar/senyap.
      await android?.createNotificationChannel(AndroidNotificationChannel(
        adzanChannelId,
        'Adzan Waktu Shalat',
        description: 'Notifikasi adzan setiap masuk waktu shalat',
        importance: Importance.max,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('adzan'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        // Pola getar ditulis di level channel, bukan hanya di level notifikasi,
        // supaya channel yang benar-benar baru memakainya.
        vibrationPattern: Int64List.fromList([0, 500, 300, 500]),
        showBadge: true,
      ));
      await android?.createNotificationChannel(const AndroidNotificationChannel(
        reminderChannelId,
        'Pengingat Sholat',
        description: 'Pengingat sebelum dan setelah waktu shalat',
        importance: Importance.high,
        playSound: true,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        showBadge: true,
      ));
      await android?.createNotificationChannel(const AndroidNotificationChannel(
        checkInChannelId,
        'Konfirmasi Sholat',
        description:
            'Pertanyaan apakah sholat sudah ditunaikan, 60 menit setelah waktu',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      ));
    } catch (e) {
      debugPrint('Gagal menyiapkan channel notifikasi: $e');
    }
  }

  /// Minta izin notifikasi (Android 13+) & exact alarm.
  /// Kembalikan true bila izin notifikasi diberikan.
  static Future<bool> requestPermissions() async {
    await init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final notifGranted =
          await android?.requestNotificationsPermission() ?? false;
      await android?.requestExactAlarmsPermission();
      return notifGranted;
    } catch (_) {
      return false;
    }
  }

  /// True bila aplikasi boleh menjadwalkan alarm tepat waktu.
  static Future<bool> canScheduleExactAlarms() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// True bila notifikasi aplikasi diizinkan di level sistem.
  static Future<bool> areNotificationsEnabled() async {
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Mode penjadwalan yang diizinkan perangkat: exact bila boleh,
  /// kalau tidak pakai inexact agar tetap terjadwal (bisa sedikit telat).
  static Future<AndroidScheduleMode> _effectiveScheduleMode() async {
    if (await canScheduleExactAlarms()) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Handle tap / action button saat aplikasi hidup.
  static Future<void> _onNotificationAction(
      NotificationResponse response) async {
    await _handleResponse(response);
  }

  /// Handle action saat aplikasi di-background/terminated.
  @pragma('vm:entry-point')
  static Future<void> _onBackgroundAction(NotificationResponse response) async {
    // Background isolate belum menjalankan registrasi plugin, sehingga
    // SharedPreferences justru melempar MissingPluginException di sini dan
    // errornya ditelan tanpa jejak. Akibatnya notifikasi adzan yang diketuk
    // dari layar kunci sama sekali tidak melakukan apa-apa. Baris ini wajib.
    DartPluginRegistrant.ensureInitialized();
    // Tunggu sampai selesai. Callback top-level yang return lebih awal bisa
    // membuat isolate dihentikan sebelum SharedPreferences/zonedSchedule
    // selesai ditulis, sehingga tombol "Sudah Sholat"/"Tunda" hilang begitu
    // saja.
    await _handleResponse(response);
  }

  static Future<void> _handleResponse(NotificationResponse response) async {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    final parts = payload.split('|');
    if (parts.length < 2) return;

    // Format payload: "<kind>|<prayerName>", kind = adhan / reminder.
    final prayerName = parts[1];
    final actionId = response.actionId ?? '';

    if (actionId == 'snooze' || parts[0] == 'snooze') {
      await snoozeAdhan(prayerName);
      return;
    }
    if (actionId == 'mark_done' || parts[0] == 'mark_done') {
      await _markPrayerCompleted(prayerName);
      return;
    }
    // Tap badan notifikasi adzan -> tandai sebagai "pending adzan" agar
    // aplikasi saat dibuka bisa menampilkan halaman alarm + memutar adzan.
    if (parts[0] == 'adhan') {
      await _savePendingAdhan(prayerName);
    }
  }

  /// Simpan adzan yang baru diketuk agar halaman alarm bisa dibuka.
  static Future<void> _savePendingAdhan(String prayerName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pending_adhan', prayerName);
      await prefs.setString(
        'pending_adhan_at',
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      // Sengaja tidak senyap: kalau gagal, notifikasi adzan tetap muncul
      // tapi halaman Alarm tidak bisa dibuka dari notifikasi, dan itumustahil
      // ditebak dari luar tanpa log.
      debugPrint('PrayerNotif GAGAL simpan pending adzan: $e');
    }
  }

  /// Ambil & hapus pending adzan (dipakai saat aplikasi dibuka).
  static Future<String?> takePendingAdhan({int maxAgeMinutes = 10}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('pending_adhan');
      final atStr = prefs.getString('pending_adhan_at');
      if (name == null || name.isEmpty) return null;
      await prefs.remove('pending_adhan');
      await prefs.remove('pending_adhan_at');
      if (atStr != null) {
        final at = DateTime.tryParse(atStr);
        if (at != null &&
            DateTime.now().difference(at).inMinutes > maxAgeMinutes) {
          return null; // kedaluwarsa
        }
      }
      return name;
    } catch (_) {
      return null;
    }
  }

  /// Kunci SharedPreferences untuk daftar shalat yang tandainya sudah
  /// diketuk dari notifikasi tapi belum dipindahkan ke database.
  static const String _pendingMarksKey = 'prayer_pending_marks';

  /// Tandai shalat sudah tunaikan dari tombol notifikasi.
  ///
  /// Ditulis sebagai "tertunda" lebih dulu, bukan langsung ke database,
  /// karena callback notifikasi bisa berjalan di background isolate sedangkan
  /// penulisan ke Drift hanya aman di main isolate. [drainPendingMarks] yang
  /// memindahkannya ke database.
  ///
  /// Versi lama menulis ke kunci `prayer_log_<tanggal>_<shalat>` di
  /// SharedPreferences, padahal seluruh aplikasi membaca dari Drift. Tidak ada
  /// kode yang pernah membaca kunci itu, sehingga menekan "Sudah Sholat"
  /// membuat notifikasi hilang tanpa ada efek apa pun.
  static Future<void> _markPrayerCompleted(String prayerName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pending = prefs.getStringList(_pendingMarksKey) ?? <String>[];
      if (pending.contains(prayerName)) return;
      pending.add(prayerName);
      await prefs.setStringList(_pendingMarksKey, pending);
    } catch (e) {
      debugPrint('gagal menandai $prayerName dari notifikasi: $e');
    }
  }

  /// Pindahkan tandai-yang tertunda dari notifikasi ke database.
  ///
  /// Dipanggil dari main isolate (lewat `PrayerProvider.loadToday`) karena
  /// hanya di situ Drift aman disentuh. Yang berhasil dipindahkan dihapus dari
  /// antrean; yang gagal tetap disimpan supaya tidak hilang.
  static Future<void> drainPendingMarks(
    Future<void> Function(String prayerName) apply,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList(_pendingMarksKey) ?? <String>[];
    if (pending.isEmpty) return;

    final done = <String>{};
    for (final name in pending) {
      try {
        await apply(name);
        done.add(name);
      } catch (e) {
        debugPrint('gagal menyimpan tandai $name ke database: $e');
      }
    }
    if (done.isEmpty) return;
    await prefs.setStringList(
      _pendingMarksKey,
      pending.where((name) => !done.contains(name)).toList(),
    );
  }

  /// Tunda adzan selama [minutes] menit (tombol "Tunda 5 Menit").
  static Future<void> snoozeAdhan(String prayerName, {int minutes = 5}) async {
    await init();
    final snoozeTime =
        tz.TZDateTime.now(tz.local).add(Duration(minutes: minutes));

    try {
      await _plugin.zonedSchedule(
        _snoozeIdBase + PrayerNames.all.indexOf(prayerName).clamp(0, 4),
        'Waktu Shalat $prayerName (Tunda)',
        'Sudah $minutes menit lewat, waktunya sholat $prayerName!',
        snoozeTime,
        _adzanDetails,
        androidScheduleMode: await _effectiveScheduleMode(),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'adhan|$prayerName',
      );
    } catch (e) {
      // Tombol "Tunda" akan terlihat berhasil padahal tidak menjadwalkan
      // apa pun, jadi kegagalannya harus terlihat di log.
      debugPrint('PrayerNotif GAGAL jadwalkan tunda $prayerName: $e');
    }
  }

  /// Jadwalkan notifikasi masuknya waktu shalat (berulang tiap hari).
  /// [timings] adalah map mentah dari API Aladhan (Fajr, Dhuhr, ...).
  static Future<void> scheduleAdzan({
    required Map<String, dynamic>? timings,
    required String locationName,
  }) async {
    if (timings == null) return;
    await init();

    final prayerTimes = {
      'Subuh': timings['Fajr'],
      'Dzuhur': timings['Dhuhr'],
      'Ashar': timings['Asr'],
      'Maghrib': timings['Maghrib'],
      'Isya': timings['Isha'],
    };

    // Hapus jadwal adzan lama dulu agar tidak dobel. Tunda yang masih
    // menggantung ikut dibatalkan: kalau tidak, notifikasi "Waktu Shalat X
    // (Tunda)" bisa muncul di jam biasa setelah lokasi/zona berubah.
    await cancelAdzan();

    var id = _adzanIdBase;
    for (final entry in prayerTimes.entries) {
      final currentId = id++;
      final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch('${entry.value}');
      if (m == null) continue;
      final hour = int.tryParse(m.group(1)!);
      final minute = int.tryParse(m.group(2)!);
      // Regex menerima "99:99", yang membuat DateTime melempar RangeError
      // dan menggagalkan seluruh reschedule. Satu entri rusak tidak boleh
      // menghentikan penjadwalan shalat lainnya.
      if (hour == null || minute == null || hour > 23 || minute > 59) {
        debugPrint('Adzan dilewati: jam tidak valid ("${entry.value}")');
        continue;
      }

      final now = DateTime.now();
      var target = DateTime(now.year, now.month, now.day, hour, minute);
      if (!target.isAfter(now)) {
        target = target.add(const Duration(days: 1));
      }

      await _schedule(
        currentId,
        'Waktu Shalat ${entry.key}',
        'Telah masuk waktu shalat ${entry.key} untuk $locationName. '
            'Hayya alas-shalah, hayya alal-falah.',
        target,
        _adzanDetails,
        repeatDaily: true,
        payload: 'adhan|${entry.key}',
      );
    }
  }

  /// Jadwalkan pengingat sebelum/setelah sholat sesuai preferensi pengguna.
  static Future<void> scheduleReminders(Map<String, String> times) async {
    final prefs = await SharedPreferences.getInstance();

    // Bersihkan pengingat lama lebih dulu, SEBELUM cek enable. Kalau cek ini
    // lebih dulu, jalur "pengingat dimatikan" akan keluar tanpa membatalkan
    // apa pun sehingga notifikasi lama tetap berjalan.
    await cancelReminders();
    await cancelPrayerCheckIns();

    final enabled = prefs.getBool('prayer_notifications') ?? false;
    if (!enabled || times.isEmpty) return;
    await init();

    final beforeOn = prefs.getBool('remind_before') ?? true;
    final afterOn = prefs.getBool('remind_after') ?? false;
    final beforeMin = prefs.getInt('remind_before_minutes') ?? 1;
    final afterMin = prefs.getInt('remind_after_minutes') ?? 30;

    // Ketidaksesuaian jumlah terjadwal dilaporkan, supaya kasus "pengingat
    // aktif di pengaturan tapi notifikasi tidak pernah muncul" bisa dilihat
    // bedanya dengan "pengingat dijadwalkan tapi salah waktunya".
    var dijadwalkan = 0;
    var id = _reminderIdBase;
    for (final name in PrayerNames.all) {
      final perPrayer = prefs.getBool('remind_prayer_$name') ?? true;
      if (!perPrayer) continue;
      final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(times[name] ?? '');
      if (m == null) {
        debugPrint('Pengingat $name dilewati: jam tidak terbaca '
            '("${times[name]}")');
        continue;
      }
      final hour = int.tryParse(m.group(1)!);
      final minute = int.tryParse(m.group(2)!);
      if (hour == null || minute == null || hour > 23 || minute > 59) {
        debugPrint('Pengingat $name dilewati: jam tidak valid '
            '("${times[name]}")');
        continue;
      }
      final base = DateTime.now();
      final at = DateTime(base.year, base.month, base.day, hour, minute);

      if (beforeOn) {
        await _schedule(
          id++,
          'Pengingat Sholat $name',
          '$beforeMin menit lagi waktu shalat $name',
          at.subtract(Duration(minutes: beforeMin)),
          _reminderDetails,
          repeatDaily: true,
          payload: 'reminder|$name',
        );
        dijadwalkan++;
      }
      if (afterOn) {
        await _schedule(
          id++,
          'Pengingat Sholat $name',
          'Sudah $afterMin menit lewat waktu sholat $name, '
              'apakah sudah ditunaikan?',
          at.add(Duration(minutes: afterMin)),
          _reminderDetails,
          repeatDaily: true,
          payload: 'reminder|$name',
        );
        dijadwalkan++;
      }
    }
    await schedulePrayerCheckIns(times);
    debugPrint('Pengingat selesai dijadwalkan: $dijadwalkan notifikasi');
  }

  /// Jadwalkan konfirmasi "sudah sholat?" tepat 60 menit setelah setiap
  /// waktu sholat. Berjalan bersama pengingat biasa tetapi memakai channel
  /// dan ID sendiri agar bisa dibedakan pengguna di pengaturan notifikasi.
  static Future<void> schedulePrayerCheckIns(Map<String, String> times) async {
    await cancelPrayerCheckIns();
    if (times.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('prayer_notifications') ?? false)) return;
    await init();

    var id = _checkInIdBase;
    for (final name in PrayerNames.all) {
      if (!(prefs.getBool('remind_prayer_$name') ?? true)) continue;
      final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(times[name] ?? '');
      if (m == null) continue;
      final jam = int.tryParse(m.group(1)!);
      final menit = int.tryParse(m.group(2)!);
      if (jam == null || menit == null || jam > 23 || menit > 59) {
        debugPrint('Konfirmasi $name dilewati: jam tidak valid "${times[name]}"');
        continue;
      }
      final hari = DateTime.now();
      final waktuSholat = DateTime(hari.year, hari.month, hari.day, jam, menit);
      await _schedule(
        id++,
        'Sudah sholat $name?',
        '$_checkInDelayMinutes menit telah berlalu sejak waktu sholat $name. '
            'Apakah kamu sudah sholat?',
        waktuSholat.add(const Duration(minutes: _checkInDelayMinutes)),
        _checkInDetails,
        repeatDaily: true,
        payload: 'checkin|$name',
      );
    }
  }

  /// Batalkan kelima notifikasi konfirmasi harian.
  static Future<void> cancelPrayerCheckIns() async {
    await init();
    for (var i = 0; i < PrayerNames.total; i++) {
      await _plugin.cancel(_checkInIdBase + i);
    }
  }

  /// Batalkan semua notifikasi (saat pengguna mematikan notifikasi shalat).
  static Future<void> cancelAll() => _plugin.cancelAll();

  /// Batalkan jadwal adzan harian dan tunda yang masih menggantung.
  static Future<void> cancelAdzan() async {
    for (var i = 0; i < 5; i++) {
      await _plugin.cancel(_adzanIdBase + i);
      await _plugin.cancel(_snoozeIdBase + i);
    }
  }

  /// Batalkan semua jadwal pengingat (reminder).
  ///
  /// Sebelumnya tidak ada jalur kode yang bisa membatalkan pengingat:
  /// `cancelAdzan()` hanya menyentuh ID adzan, sedangkan satu-satunya
  /// pembatal pengingat berada di dalam [scheduleReminders] yang me-return
  /// lebih dulu saat pengingat dimatikan. Akibatnya begitu pengingat aktif
  /// sekali, notifikasi "X menit lagi waktu shalat" tetap muncul setiap hari
  /// walaupun pengguna sudah mematikan switch-nya.
  static Future<void> cancelReminders() async {
    await init();
    for (var i = 0; i < _reminderIdCount; i++) {
      await _plugin.cancel(_reminderIdBase + i);
    }
  }

  /// Batalkan adzan sekaligus pengingat. Dipakai saat pengguna mematikan
  /// notifikasi shalat dari mana pun.
  static Future<void> cancelAllPrayerNotifications() async {
    await cancelAdzan();
    await cancelReminders();
    await cancelPrayerCheckIns();
  }

  /// Terapkan ulang semua penjadwalan dari preferensi & cache terakhir.
  /// Dipanggil saat aplikasi dibuka dan setelah pengingat diubah.
  ///
  /// Cache dari versi metode lama (mis. ISNA) TIDAK dipakai agar adzan
  /// tidak berbunyi pada waktu yang salah; jadwal baru diambil saat
  /// halaman Jadwal Shalat dibuka (online).
  static Future<void> rescheduleAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('prayer_timings_cache');
    if (raw == null) return;

    Map<String, dynamic>? timings;
    try {
      final decoded = _decode(raw);
      timings = decoded['timings'] as Map<String, dynamic>?;
    } catch (_) {
      return; // cache rusak - abaikan
    }
    if (timings == null) return;

    // Abaikan cache yang dihitung dengan metode lama.
    final cachedMethod = prefs.getInt('prayer_timings_method') ?? 0;
    if (cachedMethod != PrayerApiConfig.methodVersion) return;

    final locationName = prefs.getString('prayer_location') ?? 'Jakarta';

    if (prefs.getBool('prayer_notifications') ?? false) {
      await scheduleAdzan(timings: timings, locationName: locationName);
    } else {
      await cancelAdzan();
    }

    final times = _extractTimes(timings);
    if (prefs.getBool('prayer_notifications') ?? false) {
      await scheduleReminders(times);
    } else {
      // Wajib: tanpa ini pengingat lama yang sudah terjadwal tidak pernah
      // dibatalkan, sehingga notifikasi tetap muncul setelah dimatikan.
      await cancelReminders();
      await cancelPrayerCheckIns();
    }
  }

  static Map<String, String> _extractTimes(Map<String, dynamic> timings) {
    const keys = {
      'Subuh': 'Fajr',
      'Dzuhur': 'Dhuhr',
      'Ashar': 'Asr',
      'Maghrib': 'Maghrib',
      'Isya': 'Isha',
    };
    final out = <String, String>{};
    keys.forEach((name, key) {
      final raw = '${timings[key] ?? ''}';
      final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
      if (m != null) out[name] = '${m.group(1)}:${m.group(2)}';
    });
    return out;
  }

  static Map<String, dynamic> _decode(String raw) =>
      jsonDecode(raw) as Map<String, dynamic>;

  /// Indeks ayat untuk suatu tanggal. [offset] dipakai supaya notifikasi
  /// malam tidak memakai ayat yang sama dengan pagi.
  static int indeksAyat(DateTime tanggal, {int offset = 0}) {
    final hariKe = tanggal.difference(DateTime(tanggal.year)).inDays;
    return (hariKe + offset) % _ayatSumber.length;
  }

  /// Jadwalkan dua ayat Al-Qur'an per hari: pagi dan malam.
  ///
  /// Ayatnya bergilir tiap hari. Karena Android menyimpan teksnotifikasi
  /// bersama jadwal, fungsi ini dipanggil ulang setiap aplikasi dibuka untuk
  /// memperbarui teks dua notifikasi harian itu.
  static Future<void> scheduleAyatHarian() async {
    final prefs = await SharedPreferences.getInstance();
    final aktif = prefs.getBool(_kunciAyatHarian) ?? true;
    if (!aktif) {
      await _plugin.cancel(_ayatIdPagi);
      await _plugin.cancel(_ayatIdMalam);
      return;
    }

    if (QuranRepository.surahs.isEmpty) await QuranRepository.init();

    final sekarang = DateTime.now();
    final pagi = _teksAyat(_ayatSumber[indeksAyat(sekarang)]);
    final malam = _teksAyat(
      _ayatSumber[indeksAyat(sekarang, offset: _ayatSumber.length ~/ 2)],
    );
    if (pagi == null || malam == null) {
      debugPrint('Ayat harian belum siap: data Qur\'an belum termuat.');
      return;
    }

    await _plugin.cancel(_ayatIdPagi);
    await _plugin.cancel(_ayatIdMalam);

    final tanggal = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
    );

    await _schedule(
      _ayatIdPagi,
      'Ayat Al-Qur\'an Pagi',
      pagi,
      tanggal.add(const Duration(hours: _jamPagi)),
      _detailsAyat(pagi),
      repeatDaily: true,
      payload: 'ayat|pagi',
    );
    await _schedule(
      _ayatIdMalam,
      'Ayat Al-Qur\'an Malam',
      malam,
      tanggal.add(const Duration(hours: _jamMalam)),
      _detailsAyat(malam),
      repeatDaily: true,
      payload: 'ayat|malam',
    );
  }

  static String? _teksAyat((int surah, int ayah) referensi) {
    final ayat = QuranRepository.verses(referensi.$1);
    final nomor = referensi.$2;
    if (nomor < 1 || nomor > ayat.length) return null;
    final ayatDipilih = ayat[nomor - 1];
    final terjemahan = ayatDipilih.translation.trim();
    return '${ayatDipilih.arabic}\n$terjemahan';
  }

  static NotificationDetails _detailsAyat(String isi) => NotificationDetails(
        android: AndroidNotificationDetails(
          ayatChannelId,
          'Ayat Al-Qur\'an',
          channelDescription: 'Dua ayat Al-Qur\'an setiap pagi dan malam',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(isi),
        ),
      );

  static Future<void> _schedule(
    int id,
    String title,
    String body,
    DateTime when,
    NotificationDetails details, {
    required bool repeatDaily,
    String? payload,
  }) async {
    var target = tz.TZDateTime(
      tz.local,
      when.year,
      when.month,
      when.day,
      when.hour,
      when.minute,
    );
    if (!target.isAfter(tz.TZDateTime.now(tz.local))) {
      target = target.add(const Duration(days: 1));
    }
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        target,
        details,
        androidScheduleMode: await _effectiveScheduleMode(),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
        payload: payload,
      );
    } catch (e) {
      // Izin/penjadwalan tidak tersedia - coba mode hemat sekali lagi.
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          target,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
          payload: payload,
        );
      } catch (e2) {
        // DICATAT, bukan ditelan. Dua `catch` senyap berturut-turut di sini
        // membuat "pengingat tidak pernah terjadwal" MustahilSeen Without jejak
        // apa pun: settings terlihat aktif, tidak ada error, notifikasi tidak
        // pernah muncul.
        debugPrint(
          'GAGAL menjadwalkan notifikasi id=$id "$title": $e / $e2',
        );
      }
    }
  }
}
