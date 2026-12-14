# Checklist Rilis Play Store — Istiqamah

## 1. ID AdMob (WAJIB)

Build debug memakai **ID uji resmi Google**. ID uji di produksi melanggar
kebijakan AdMob dan bisa membuat akun ditangguhkan.

1. Buat app di https://apps.admob.com dan 4 unit iklan: Banner, App Open,
   Interstitial, Rewarded.
2. Build rilis dengan menyuntik ID lewat Gradle property + dart-define:

```powershell
flutter build apk --release `
  -PadmobAppId=ca-app-pub-XXXXXXXXXXXX~YYYYYYYYYY `
  --dart-define=ADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXX~YYYYYYYYYY `
  --dart-define=ADMOB_BANNER_ID=ca-app-pub-XXXXXXXXXXXX/YYYYYYYYYY `
  --dart-define=ADMOB_APP_OPEN_ID=ca-app-pub-XXXXXXXXXXXX/YYYYYYYYYY `
  --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXXXXXXXXXXX/YYYYYYYYYY `
  --dart-define=ADMOB_REWARDED_ID=ca-app-pub-XXXXXXXXXXXX/YYYYYYYYYY
```

`ADMOB_APP_ID` dan `-PadmobAppId` **harus sama**. Yang pertama dipakai SDK Dart,
yang kedua ditulis ke `AndroidManifest.xml` lewat `manifestPlaceholder`.

Tanpa perintah ini, aplikasi masih bisa di-build tetapi memakai ID uji.

## 2. Firebase

- [ ] Authentication: Email/Password aktif
- [ ] Authentication: Google aktif
- [ ] SHA-1 **debug** dan **rilis** terdaftar di Project settings
- [ ] `android/app/google-services.json` sesuai package `app.istiqamah.app`
- [ ] Firestore aktif (region `asia-singapore`)
- [ ] Cloud Storage opsional — kalau aktif, publish `storage.rules`

Lihat `FIREBASE_SETUP.md` untuk langkah lengkap.

## 3. Android

- [ ] `USE_EXACT_ALARM` sudah dihapus dari `AndroidManifest.xml` — izin ini
      hanya diperbolehkan untuk aplikasi alarm/timer/kalender dan bisa membuat
      aplikasi pengingat sholat ditolak. `SCHEDULE_EXACT_ALARM` + izin runtime
      sudah cukup.
- [ ] `versionCode` dinaikkan tiap rilis (`android/app/build.gradle`)
- [ ] `versionName` diperbarui
- [ ] `android/key.properties` berisi kredensial keystore rilis (file ini
      sudah ada di `.gitignore`)
- [ ] build rilis memakai `signingConfigs.rilis`, bukan `debug`

> Kalau `key.properties` tidak ada, build rilis diam-diam memakai signing debug.
> APK seperti itu **tidak boleh** diunggah ke Play Store.

## 4. Verifikasi sebelum upload

```powershell
flutter analyze
flutter test
flutter build apk --release <daftar dart-define di atas>
```

Setelah dipasang:
- [ ] Masuk dengan Email/Password **dan** Google berhasil
- [ ] Iklan menampilkan iklan nyata, bukan "Test Ad"
- [ ] Notifikasi sholat muncul tepat waktu
- [ ] Bookmark/riwayat tersinkron di dua perangkat
- [ ] Ganti nama & ganti kata sandi berhasil
- [ ] Hapus akun benar-benar menghapus data
- [ ] Tidak ada log `FotoProfil GAGAL` / `permission-denied`

## 5. Play Store

- [ ] Kebijakan privasi publik (URL)
- [ ] Form *Data Safety* diisi sesuai data yang dikumpulkan
- [ ] Deskripsi & screenshot sesuai fitur aktif
- [ ] Fitur "Hapus akun" tersedia di dalam aplikasi (sudah ada di Pengaturan)
      dan URL penghapusan akun diisi jika diperlukan

## Catatan

`KonfigurasiIklan.pakaiIdUji` bisa dipakai untuk mendeteksi build yang masih
memakai ID uji.
