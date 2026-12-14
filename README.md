# Quranku

Starter project aplikasi Al-Qur'an Android dengan Flutter. Dibuat offline-first agar pembacaan inti dapat berjalan tanpa internet.

## Fitur starter
- Splash screen dan onboarding sederhana
- Home dengan lanjutkan membaca dan ayat hari ini
- Daftar surah
- Pembaca ayat Arab + terjemahan
- Bookmark lokal
- Pencarian surah
- Pengaturan tema dan ukuran font
- Struktur database Drift/SQLite siap dikembangkan
- Branding dan logo Quranku

## Menjalankan
```bash
flutter pub get
flutter run
```

Jika ingin membuat database Drift hasil generate:
```bash
dart run build_runner build --delete-conflicting-outputs
```

## Catatan data Quran
Dataset Al-Qur'an dan terjemahan disimpan di `assets/data/quran_arab.json`, `quran_indonesia.json`, dan `quran_transliteration.json`. Pastikan sumber serta lisensinya sudah diverifikasi sebelum publikasi.

## Logo
Logo vector tersedia di `assets/icons/quranku_logo.svg`. PNG dapat dibuat dari SVG untuk launcher/store listing.
