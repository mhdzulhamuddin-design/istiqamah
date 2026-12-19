# Mengecilkan Ukuran APK

## Ukuran hasil build saat ini

| File | Ukuran | Keterangan |
|---|---:|---|
| `app-debug.apk` | 219,8 MB | Build debug, **jangan dibagikan/dipasang sebagai rilis** |
| `app-release.aab` | **48,3 MB** | AAB upload Play Store (ARM-only, obfuscated) |
| `app-release.apk` | 61,4 MB | Release universal lama (11 Des), sudah usang |
| `app-arm64-v8a-release.apk` | 38,3 MB | Release per-ABI lama (12 Des), sudah usang |
| `app-armeabi-v7a-release.apk` | 36,0 MB | Release per-ABI lama (12 Des), sudah usang |

Dibanding APK debug universal, APK release per-ABI lebih kecil **sekitar 83%**.

## Kenapa debug sangat besar
`kernel_blob.bin` saja 78 MB, ditambah `libflutter.so` yang belum di-strip untuk 4 arsitektur (`arm64-v8a`, `armeabi-v7a`, `x86`, `x86_64`) total sekitar 146 MB. Ini memang bawaan Flutter dan tidak bisa dikecilkan banyak tanpa mengorbankan fitur debug/hot reload.

## Cara build APK kecil
```powershell
flutter build apk --release --split-per-abi `
  --target-platform android-arm,android-arm64 --no-pub
```

Hasil ada di `build\app\outputs\flutter-apk\`:
- `app-arm64-v8a-release.apk` — untuk hampir semua ponsel modern.
- `app-armeabi-v7a-release.apk` — untuk ponsel lama 32-bit.

`--split-per-abi` kini berfungsi karena `android/app/build.gradle` mengaktifkan `splits.abi` **hanya** saat property `split-per-abi=true` dikirim Flutter. Build biasa (`flutter run`, `flutter build apk --debug/--release`) tetap menghasilkan satu APK.

## AAB untuk Play Store (terkecil)
```powershell
flutter build appbundle --release --no-pub `
  --target-platform android-arm,android-arm64 `
  --split-debug-info=build/symbols --obfuscate
```
Hasil: `build\app\outputs\bundle\release\app-release.aab` — **48,3 MB**
(turun dari 62,7 MB). Play Store akan membuat unduhan per perangkat yang
lebih kecil lagi karena hanya mengirim ABI yang diperlukan.

Penghematan lain yang sudah diterapkan:
- `adzan.mp3` dikompresi 128 kbps stereo → 64 kbps mono: **3,92 MB → 1,96 MB**
  per salinan (asalnya ada dua salinan: `assets/audio/` dan `res/raw/`).
- Ikon Material di-tree-shake: 1,6 MB → ~35 KB.
- Library x86/x86_64 tidak disertakan lagi di AAB.

## Memasang
```powershell
$adb = "C:\Users\User\AppData\Local\Android\sdk\platform-tools\adb.exe"
& $adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Saat berpindah dari APK universal ke APK split (atau sebaliknya), uninstall dulu:
```powershell
& $adb uninstall app.istiqamah.app
```

## Optimisasi yang sudah aktif
- `minifyEnabled = true` dan `shrinkResources = true` di `build.gradle`.
- Tree-shake ikon Material (1,6 MB → 35 KB).
- Rilis sudah memakai R8/ProGuard dan AOT, bukan JIT seperti debug.

## Catatan
- `res/raw/adzan.mp3` (3,9 MB) dan `assets/audio/adzan.mp3` (3,9 MB) keduanya diperlukan: yang pertama untuk suara notifikasi native, yang kedua untuk pemutar di aplikasi. Menghapus salah satunya akan mematikan adzan.
- Masih ada peringatan font `CupertinoIcons` saat build karena paket `cupertino_icons` tidak dipasang; tidak berpengaruh ke ikon Material yang dipakai aplikasi.
