# Verifikasi Dukungan Halaman 16 KB

Diperiksa ulang: 16 Desember 2026 pada `build/app/outputs/flutter-apk/app-debug.apk`
(dibangun dengan `compileSdk/targetSdk = 36`, sudah termasuk `flutter_pdfview`).

Perintah:
```powershell
python tool/check_16kb.py
```

Syarat: setiap `PT_LOAD` pada `.so` 64-bit harus memiliki `p_align >= 0x4000`
(16384 byte) dan `p_offset % 0x4000 == p_vaddr % 0x4000`.

| Library arm64 | `p_align` minimum | Kongruen | Status |
|---|---:|---|---|
| `libVkLayer_khronos_validation.so` | `0x10000` | Ya | Lolos |
| `libc++_shared.so` | `0x4000` | Ya | Lolos |
| `libdatastore_shared_counter.so` | `0x4000` | Ya | Lolos |
| `libflutter.so` | `0x10000` | Ya | Lolos |
| `libjniPdfium.so` | `0x4000` | Ya | Lolos |
| `libmodft2.so` | `0x4000` | Ya | Lolos |
| `libmodpdfium.so` | `0x4000` | Ya | Lolos |
| `libmodpng.so` | `0x4000` | Ya | Lolos |
| `libsqlite3.so` | `0x4000` | Ya | Lolos |

**Hasil: 0 library bermasalah.** Semua kode native 64-bit kompatibel dengan
perangkat berhalaman 16 KB.

Catatan: pemeriksaan ini memakai APK debug yang belum di-strip. Alignment
ditentukan saat linking dan tidak berubah saat strip/minify, jadi hasilnya
berlaku untuk release/AAB. Tetap lakukan uji internal di Play Console karena
Google juga memeriksa bundle final.
