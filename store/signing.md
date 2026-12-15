# Play App Signing & Kunci Rilis

Diperiksa: 13 Desember 2026.

## Kunci yang dipakai
- File: `android/istiqamah-upload.jks`
- Alias: `istiqamah-upload`
- Tipe: PKCS12
- SHA-256: `DC:97:FE:DA:A5:F8:F9:78:2A:28:76:37:66:8D:54:A1:AF:E0:0C:38:8F:4B:1B:CD:76:26:B4:88:23:54:98:4E`
- Konfigurasi: `android/key.properties` (jalur keystore, alias, dan kata sandi).

`key.properties` **tidak boleh ikut ke version control** (sudah ada di
`.gitignore`). `build.gradle` otomatis memakai signing ini untuk build release;
kalau berkasnya hilang, release jatuh ke signing debug dan **tidak boleh**
di-upload ke Play.

## Langkah di Play Console
1. Buka aplikasi → **Setup → App integrity → App signing**.
2. Pilih **Use Google Play App Signing** dan ikuti alurnya.
3. Upload kunci aplikasi (`istiqamah-upload.jks`) sebagai **upload key**.
4. Simpan sertifikat app signing yang diberikan Google; sertifikat inilah yang
   dipakai Play untuk menandatangani AAB final.
5. Setelah enrolled, build AAB tanpa mengubah keystore:
   ```powershell
   flutter build appbundle --release --no-pub -PadmobAppId=ca-app-pub-XXXX~YYYY
   ```
6. Versi saat ini `1.0.0+4` (`versionCode = 4`). Naikkan `+4` menjadi `+4`
   untuk setiap unggahan baru.

## Backup
- Simpan `android/istiqamah-upload.jks` dan `android/key.properties` di lokasi
  terpisah dan terenkripsi (mis. pengelola kata sandi tim).
- Kehilangan upload key masih bisa diajukan reset lewat Play Console, tetapi
  butuh verifikasi kepemilikan. Kehilangan **app signing key** tidak bisa
  diperbaiki —— aplikasi tidak akan bisa diperbarui.

## Verifikasi lokal
```powershell
keytool -list -keystore android\istiqamah-upload.jks
```
Masukkan store password dari `key.properties` saat diminta.
