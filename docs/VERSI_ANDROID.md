# Versi Android yang Didukung

Sumber kebenaran: `android/app/build.gradle` (`minSdk = 23`, `compileSdk = 36`, `targetSdk = 36`) dan manifest hasil build (`minSdkVersion="23"`, `targetSdkVersion="36"`).

| Android | API level | Status |
|---|---:|---|
| 6.0 Marshmallow | 23 | **Minimum** — versi tertua yang bisa memasang aplikasi |
| 7.0 Nougat | 24 | Didukung |
| 7.1 Nougat | 25 | Didukung |
| 8.0 Oreo | 26 | Didukung |
| 8.1 Oreo | 27 | Didukung |
| 9 Pie | 28 | Didukung |
| 10 | 29 | Didukung |
| 11 | 30 | Didukung |
| 12 | 31 | Didukung |
| 12L | 32 | Didukung |
| 13 | 33 | Didukung |
| 14 | 34 | Didukung |
| 15 | 35 | Didukung |
| 16 | 36 | **Target** (`targetSdk = 36`, wajib Play Store sejak 31 Agu 2026) |

## Catatan
- **Di bawah Android 6.0 (API < 23) tidak bisa dipasang** (`INSTALL_FAILED_OLDER_SDK`). Batas ini bukan pilihan bebas: `firebase_auth` 23.x mensyaratkan minimal API 23.
- Android 16 (API 36) adalah target saat ini. Perubahan perilaku yang perlu diuji: edge-to-edge wajib (tidak bisa opt-out), animasi prediktif back, dan `onBackPressed`/`KEYCODE_BACK` tidak lagi dipanggil. Aplikasi sudah memakai `SafeArea` di sebagian besar halaman.
- Fitur yang bergantung jaringan — login, check-in & bintang berbasis Firestore, iklan, notifikasi — memerlukan **Google Play Services** yang masih didukung. Pada Android 6.0/7.x, pembaruan Play Services sering menjadi prasyarat agar fitur tersebut berfungsi.
- Build saat ini memakai Flutter 3.27.2 dengan `compileSdk` 36 dan NDK 27.0.12077973.
