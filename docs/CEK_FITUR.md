# Hasil Cek Semua Fitur

Diperiksa: 25 Desember 2026.

## Ringkasan
- **22 entri fitur** di `AppFeatures.all`, **21 ditampilkan** (`Lanjut Baca` disembunyikan).
- **6 grup aktif**: Al-Qur'an, Sholat & Ibadah, Doa & Dzikir, Waktu & Navigasi, Murottal, Kabar.
- **38 rute** terdaftar di `lib/app/app.dart`; semua rute fitur di registry punya padanan.
- **1025 tes lolos**, `dart analyze lib` tanpa error/warning.
- Tidak ada fitur stub/`UnimplementedError`. Placeholder yang ada hanya untuk kondisi loading/gagal muat (gambar berita, thumbnail kajian, jadwal belum tersedia).

## Fitur di registry

| Grup | Fitur | Rute | Status | Catatan |
|---|---|---|---|---|
| Al-Qur'an | Al-Qur'an | `/quran` | Aktif | 114 surah, Arab + terjemahan + transliterasi dari aset lokal |
| Al-Qur'an | Lanjut Baca | `/quran` | **Tersembunyi** | Tidak muncul di Semua Fitur/pencarian; rute sama dengan Al-Qur'an |
| Al-Qur'an | Bookmark | `/bookmark` | Aktif | Tersimpan lokal (Drift/SQLite) |
| Al-Qur'an | Riwayat Bacaan | `/reading-history` | Aktif | Riwayat ayat yang dibaca |
| Sholat & Ibadah | Jadwal Shalat | `/prayer-times` | Aktif | Aladhan + cache; fallback saat offline |
| Sholat & Ibadah | Istiqamah | `/istiqamah` | Aktif | Streak & target ibadah |
| Sholat & Ibadah | Pengingat Sholat | `/prayer-reminders` | Aktif | Notifikasi sebelum/sesudah + konfirmasi otomatis 60 menit setelah shalat |
| Sholat & Ibadah | Panduan Sholat | `/panduan-sholat` | Aktif | Wudhu, syarat, tata cara, posisi |
| Sholat & Ibadah | Tuntunan Shalat | `/tuntunan-shalat` | Aktif | Kartu Beranda + pembaca PDF lokal (Risalah Tuntunan Shalat Lengkap) |
| Sholat & Ibadah | Riwayat Sholat | `/prayer-history` | Aktif | Rekap kehadiran harian/mingguan/bulanan |
| Sholat & Ibadah | Statistik Sholat | `/prayer-statistics` | Aktif | Grafik batang mingguan + persentase periode |
| Sholat & Ibadah | Ubah Lokasi | `/location` | Aktif | Kota/kabupaten Indonesia + koordinat |
| Sholat & Ibadah | Alarm Adzan | `/adhan-alarm` | Aktif | Suara native + pemutar dalam aplikasi |
| Doa & Dzikir | Doa | `/doa` | Aktif | Kumpulan doa harian |
| Doa & Dzikir | Tasbih | `/tasbih` | Aktif | Penghitung dzikir + target |
| Waktu & Navigasi | Kalender Hijriah | `/calendar` | Aktif | Ummul Qura, agenda Hijriah, keterangan tanggal, check-in |
| Waktu & Navigasi | Arah Kiblat | `/qiblat` | Aktif | Kompas bergaya emas + ikon Ka'bah, arah dinamis |
| Murottal | Pemutar Murottal | `/audio-player` | Aktif | Per surah, sinkron ayat |
| Murottal | Unduhan Murottal | `/audio-downloads` | Aktif | Kelola cache offline |
| Murottal | Pengaturan Murottal | `/audio-settings` | Aktif | Auto scroll, repeat, smart continue |
| Kabar | Kabar Islam | `/kabar-islam` | Aktif | RSS Khazanah Republika (butuh internet) |
| Kabar | Kajian | `/kajian` | Aktif | Video kajian (butuh internet) |

Tidak ada entri untuk **Pencarian**, **Pengaturan**, dan **Bantuan**: ketiganya punya pintu masuk sendiri dan sengaja tidak diduplikasi di daftar fitur.

## Fitur di luar registry (tetap aktif)
- Beranda, Pencarian global, halaman Semua Fitur, Pengaturan, Edit Profil.
- Akun: Masuk, Daftar, Lupa Sandi, Kartu Akun, sinkronisasi Firestore.
- Pemberitahuan, Cadangan Data, Pusat Bantuan, Kebijakan Privasi, Kirim Masukan, Tentang Aplikasi (dari menu Pengaturan).
- Splash, onboarding/slider, widget shalat & ibadah hari ini, **tanpa iklan**, 7 pilihan tema warna (gradasi ikon mengikuti tema), tema gelap, ukuran font, dan bahasa (pemilih bahasa disembunyikan; UI selalu Indonesia).
- Doa umum setelah shalat fardhu (13 rangkaian sesuai referensi NU Online) di halaman Jadwal Shalat.

## Fitur yang sudah dihapus
- **Masjid Terdekat** — halaman, layanan, rute, dan tesnya dihapus.
- **Integrasi web admin** — folder `admin/` dihapus, tidak ada sisa kode di APK.
- **Grup Bantuan** — 5 entri registry dan enum grupnya dihapus; halamannya masih bisa dibuka dari Pengaturan.

## Ketergantungan
- **Akun/Firestore**: check-in (`users/{uid}/check_in/{yyyy-MM-dd}`) dan bintang (`users/{uid}.bintang`). Tanpa akun → tidak bisa check-in dan bintang 0.
- **Internet**: Kabar Islam, Kajian, jadwal shalat pertama kali, sinkronisasi akun, iklan.
- **Lokal/offline**: Al-Qur'an, bookmark, riwayat, doa, tasbih, panduan sholat, murottal terunduh, kalender Hijriah, widget.

## Cara pemeriksaan
- Konsistensi rute: setiap `route` di `AppFeatures.all` dicocokkan dengan `path:` di `app.dart` — semua cocok.
- Aset: semua berkas di `assets/` memiliki ukuran > 0 (divalidasi `test/suite_1000_test.dart`).
- Dependensi: tidak ada paket runtime yang tidak dipakai; yang tanpa import langsung adalah `build_runner`, `drift_dev`, `fake_cloud_firestore`, `flutter_launcher_icons` (dev/build tooling) dan `sqlite3_flutter_libs` (plugin native).
- Tes: `flutter test` → **1038 passed**.
- Statis: `dart analyze lib` → **No issues** (error/warning nol).
