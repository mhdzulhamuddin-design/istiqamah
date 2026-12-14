# Justifikasi Izin Sensitif — Play Console

Diperbarui: 13 Desember 2026. Dokumen ini menggantikan draf lama yang masih
menyebut `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, dan `USE_EXACT_ALARM`.
Rujuk ke nama berkas/fungsi, bukan nomor baris, agar tidak cepat basi.

Izin yang benar-benar ada di manifest: `INTERNET`, `POST_NOTIFICATIONS`,
`USE_FULL_SCREEN_INTENT`, `SCHEDULE_EXACT_ALARM`, `WAKE_LOCK`,
`RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `FOREGROUND_SERVICE`,
`FOREGROUND_SERVICE_MEDIA_PLAYBACK`, dan `CAMERA`.

---

## 1. POST_NOTIFICATIONS
**Diminta di:** `PrayerNotificationService.requestPermissions()`, dipanggil dari
`lib/main.dart` saat aplikasi dibuka serta dari halaman Pengaturan Pengingat.
Pengguna boleh menolak.

**Alasan:** aplikasi mengirim notifikasi waktu shalat, adzan, dan pengingat
sebelum/sesudah shalat sesuai pengaturan pengguna. Tanpa izin ini, fungsi
pengingat tidak berjalan sama sekali.

## 2. USE_FULL_SCREEN_INTENT
**Dipakai di:** kanal notifikasi `prayer_adzan_v4` pada
`lib/features/prayer/services/prayer_notification_service.dart`
(`fullScreenIntent: true`, kategori `alarm`).

**Alasan:** notifikasi adzan harus tampil sebagai layar penuh saat perangkat
terkunci agar adzan langsung terdengar walau layar mati. Kanal pengingat biasa
memakai `fullScreenIntent: false`, jadi layar penuh hanya untuk adzan — bukan
video, panggilan, atau alarm jam.

## 3. SCHEDULE_EXACT_ALARM
**Diminta di:** `lib/main.dart` (permintaan persetujuan) dan
`PrayerNotificationService._effectiveScheduleMode()`.

**Alasan:** notifikasi shalat harus muncul tepat pada waktunya. Aplikasi tidak
memaksa: fungsi tersebut memeriksa `canScheduleExactAlarms()` lebih dulu dan
jika ditolak beralih ke `inexactAllowWhileIdle`. Notifikasi tetap muncul.
Izin `USE_EXACT_ALARM` **tidak** dipakai (Play membatasi izin itu).

## 4. WAKE_LOCK
**Dipakai oleh:** penjadwalan notifikasi lokal
(`flutter_local_notifications`) saat alarm tepat waktu membangunkan perangkat.

**Alasan:** tanpa wake lock, notifikasi adzan yang dijadwalkan bisa tertunda
saat perangkat dalam doze. Kunci dilepas setelah notifikasi ditampilkan.

## 5. RECEIVE_BOOT_COMPLETED
**Dipakai di:** `ScheduledNotificationBootReceiver` di manifest.

**Alasan:** alarm yang dijadwalkan sistem hilang setelah perangkat dinyalakan
ulang. Receiver ini hanya memulihkan jadwal; tidak menampilkan notifikasi dan
tidak mengirim data. Notifikasi tetap ditampilkan oleh
`ScheduledNotificationReceiver`.

## 6. VIBRATE
**Dipakai di:** `AdhanPlayer` saat memutar adzan.

**Alasan:** memberi isyarat getar ketika adzan berbunyi dan pengguna mengizinkan
getar. Tidak dipakai untuk notifikasi iklan atau analitik.

## 7. FOREGROUND_SERVICE + FOREGROUND_SERVICE_MEDIA_PLAYBACK
**Dipakai di:** `com.ryanheise.audioservice.AudioService` (manifest) lewat
`just_audio_background` pada pemutar murottal.

**Alasan:** pengguna memutar murottal secara eksplisit. Foreground service
dengan tipe `mediaPlayback` menjaga pemutaran tetap berjalan saat aplikasi
ditutup atau layar dimatikan, dan menampilkan notifikasi media yang bisa
dihentikan pengguna. Tidak ada layanan latar belakang diam-diam.

## 8. CAMERA
**Diminta di:** `FotoProfilService.pilih()` memakai `ImagePicker` dengan
`ImageSource.camera`.

**Alasan:** pengguna bisa memilih foto profil dari kamera. Izin bersifat
opsional; pengguna juga bisa memilih dari galeri atau tidak mengganti foto
sama sekali. `uses-feature android.hardware.camera` ditandai
`android:required="false"`, sehingga perangkat tanpa kamera tetap bisa
memasang aplikasi. Foto yang diambil hanya disimpan lokal di perangkat, tidak
diunggah ke server.

## 9. INTERNET
**Alasan:** dibutuhkan untuk jadwal shalat (Aladhan), doa online, audio
murottal, video kajian, Google Sign-In, Firebase (akun, check-in, bintang,
foto profil), dan AdMob. Fitur inti Al-Qur'an, doa, tasbih, dan kalender tetap
berjalan offline.

---

## Izin yang sudah dihapus
| Izin | Alasan penghapusan |
|---|---|
| `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | Fitur Masjid Terdekat sudah dihapus; tidak ada lagi pemanggil GPS. Jadwal shalat memakai daftar kota. |
| `USE_EXACT_ALARM` | Tidak dipakai dan dibatasi Play. Memakai `SCHEDULE_EXACT_ALARM` dengan fallback inexact. |
| `READ/WRITE_EXTERNAL_STORAGE` | Tidak dipakai; foto profil memakai `ImagePicker` dan path aplikasi. |

## Ringkasan untuk reviewer
- Tidak ada izin lokasi, mikrofon, kontak, atau penyimpanan umum.
- Tidak ada pelacakan lokasi latar belakang.
- Semua notifikasi dapat dimatikan pengguna dari Pengaturan aplikasi.
- Back behavior memakai `android:enableOnBackInvokedCallback="true"` sesuai
  Android 16.
