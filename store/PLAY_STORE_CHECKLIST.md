# Kesiapan Rilis Play Store — Istiqamah

Diperiksa: 13 Desember 2026. **Dokumen ini menggantikan draf lama** di folder
`store/` untuk hal yang menyangkut data, izin, dan fitur.

## Ringkasan
| Item | Status |
|---|---|
| Keaslian aplikasi & fitur utama | Siap |
| Signing rilis (`key.properties` + `istiqamah-upload.jks`) | Siap |
| Versi `1.0.0+4` (`versionCode = 4`) | Siap, naikkan tiap upload |
| Ikon 512, feature graphic 1024×500, 6 screenshot | Siap; screenshot di-refresh 16 Des 2026 |
| Kebijakan privasi HTML/Markdown | **Live**: `https://mhdzulhamuddin-design.github.io/istiqamah/privacy/` |
| Jawaban Data Safety | Siap: `store/data_safety_answers.md` (ditulis ulang sesuai kode) |
| Justifikasi izin | Siap: `store/justifikasi_izin.md` (ditulis ulang) |
| Target SDK | **Siap: 36** (compileSdk & targetSdk sudah dinaikkan) |
| Format unggahan | **Siap**: AAB `app-release.aab` **48,2 MB** (ARM-only, obfuscated, 25 Des), versionCode 4, signed upload key |
| Iklan / AdMob | **Dihapus**: tidak ada SDK iklan, tidak perlu ID AdMob |
| Aturan Firestore | **Terbit** (14 Des 2026); akses tanpa auth ditolak 403. Storage dihapus, tetap Spark |
| Penghapusan akun via web | **Live**: `https://mhdzulhamuddin-design.github.io/istiqamah/hapus-akun/` |
| Dukungan 16 KB page size | Siap: 9 library arm64 (termasuk PDFium) lolos; `store/16kb_check.md` |

---

## 1. Blokir teknis (harus sebelum upload)
1. **Target SDK sudah dinaikkan ke 36.** `android/app/build.gradle` sekarang
   memakai `compileSdk = 36` dan `targetSdk = 36`. Perlu diuji di perangkat/
   emulator Android 16 untuk edge-to-edge dan animasi back prediktif; opsi
   `windowOptOutEdgeToEdgeEnforcement` sudah tidak berlaku di target 36.
2. **Bangun AAB**, bukan APK:
   ```powershell
   flutter build appbundle --release --no-pub
   ```
   Play mewajibkan Android App Bundle untuk aplikasi baru sejak 2021.
3. **Tidak ada AdMob.** Paket `google_mobile_ads`, banner, iklan pembuka, dan
   placeholder `admobAppId` sudah dihapus. Tidak perlu ID aplikasi iklan.
4. **Publikasikan aturan Firestore.** Berkas siap: `firestore.rules`. Deploy
   dengan `firebase deploy --only firestore:rules --project appistiqamah-5798f`
   atau salin manual di Firebase Console → Firestore → Rules → Publish.
   Firebase Storage tidak dipakai (foto profil lokal), jadi Project tetap bisa
   memakai paket Spark. Mode test Firestore kedaluwarsa dan membuka seluruh
   data pengguna.
5. **Verifikasi 16 KB page size — sudah dilakukan.** Jalankan
   `python tool/check_16kb.py`. Keempat `.so` arm64 memiliki `p_align >= 0x4000`
   dan kongruen; rincian di `store/16kb_check.md`. Tetap uji di internal track.

## 2. Kebijakan & privasi
1. **Host halaman web.** Isi folder `store/web/` siap di-hosting:
   - Firebase Hosting (`firebase deploy --only hosting`, rewrite di `firebase.json`)
     → `https://<DOMAIN>/privacy` dan `/hapus-akun`;
   - GitHub Pages (`store/github_pages.md`) → `https://<USER>.github.io/<REPO>/privacy/`
     dan `/hapus-akun/`.
   Masukkan kedua URL di Play Console.
2. **Tautan penghapusan akun berbasis web.** Halaman `account-deletion.html`
   sudah disiapkan dan bisa dipakai tanpa aplikasi terpasang. Cantumkan
   `https://<DOMAIN>/hapus-akun` pada Data safety → *Data deletion*.
3. **Data Safety sudah ditulis ulang.** `store/data_safety_answers.md` kini
   mencerminkan kode: akun (surel, nama, UID, foto opsional), check-in &
   bintang sebagai satu-satunya data server, local-only bookmark/riwayat,
   koordinat kota ke Aladhan sebagai *approximate location*, tanpa iklan, tanpa
   GPS/lokasi presisi dan tanpa `USE_EXACT_ALARM`.
4. **Justifikasi izin sudah ditulis ulang.** `store/justifikasi_izin.md`
   membahas hanya izin yang ada di manifest, termasuk `CAMERA` (opsional) dan
   `WAKE_LOCK`; tidak lagi menyebut lokasi atau `USE_EXACT_ALARM`.
5. **Content rating sudah diselaraskan.** `store/content_rating_answers.md`
   sudah menghapus rujukan Masjid Terdekat/GPS dan iklan, serta mencantumkan
   video kajian dan akun.

## 3. Store listing & operasional
- Screenshot sudah di-refresh dari golden test terbaru lewat
  `python tool/refresh_screenshots.py` — tidak ada lagi Masjid Terdekat/grup
  Bantuan.
- Teks "Apa yang baru" untuk versi `1.0.0` ada di `store/whats_new.txt`.
- **Play App Signing**: prosedur, alias, dan backup ada di `store/signing.md`
  (enrollment tetap dilakukan di Play Console).
- `versionCode` sudah naik ke `4`; naikkan lagi tiap unggahan (`+4` → `+4`).
- Uji lewat **Internal testing track** mengikuti
  `store/internal_testing_checklist.md` sebelum produksi.

## Perubahan yang sudah dilakukan saat audit
- Izin `ACCESS_FINE_LOCATION`/`ACCESS_COARSE_LOCATION` dan `uses-feature` GPS
  dihapus dari manifest karena tidak ada lagi pemanggil runtime.
- Teks Kebijakan Privasi dalam aplikasi diselaraskan dengan kode (tanpa Masjid
  Terdekat, tanpa sinkronisasi bookmark/riwayat, foto profil hanya bila
  diunggah).
- Kunci terjemahan usang (`Masjid Terdekat`, `Lokasi dan Masjid Terdekat`)
  dibersihkan dan diganti `Lokasi dan Kota`.
