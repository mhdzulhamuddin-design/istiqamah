# Checklist Internal Testing Track

Dokumen ini dipakai setelah AAB siap diunggah ke Play Console.

## Menyiapkan track
1. Play Console → **Testing → Internal testing → Create new release**.
2. Upload AAB dari `build\app\outputs\bundle\release\app-release.aab`.
3. Isi **Release name**: `1.1.0 (3)` dan teks dari `store/whats_new.txt`.
4. Simpan → **Review release** → **Start rollout to Internal testing**.
5. Tambahkan email tester, lalu bagikan tautan undangan.

## Sebelum upload
- [ ] `versionCode` sudah naik (`1.1.0+3` / `3`) dan belum pernah dipakai.
- [ ] AAB dibangun dengan ID AdMob produksi (`-PadmobAppId=...`).
- [ ] Aturan Firestore & Storage sudah terbit (`firebase deploy ...`).
- [ ] URL kebijakan privasi dan penghapusan akun sudah aktif dan bisa dibuka.
- [ ] Data Safety & content rating sudah diisi sesuai `store/`.
- [ ] Screenshot dan feature graphic sudah yang terbaru.

## Yang diuji di perangkat
### Inti (offline)
- [ ] Al-Qur'an: daftar surah, pembaca ayat, bookmark, riwayat baca.
- [ ] Doa, tasbih, panduan sholat, pengaturan tema/font.
- [ ] Kalender Hijriah: tanggal Hijriah, keterangan peristiwa, penanda check-in.
- [ ] Murottal: putar, unduh, dan pengaturan.

### Akun & data
- [ ] Masuk dengan email/password dan Google.
- [ ] Check-in berhasil, bintang bertambah 10.
- [ ] Keluar akun → bintang 0 dan tidak bisa check-in.
- [ ] Masuk lagi di perangkat lain → data check-in & bintang muncul.
- [ ] Hapus akun → akun, check-in, bintang, dan foto profil terhapus.

### Android 16 (target SDK 36)
- [ ] Edge-to-edge: header tidak tertutup status bar, tombol bawah tidak
      tertutup gesture bar.
- [ ] Back prediktif: tombol kembali berfungsi di semua halaman.
- [ ] Izin notifikasi, alarm tepat waktu, dan full-screen adzan.
- [ ] Dua widget tampil: "Shalat" dan "Ibadah Hari Ini"; keduanya memperbarui
      data saat aplikasi dibuka.

### Iklan & jaringan
- [ ] Iklan banner muncul, iklan pembuka tidak menghalangi splash.
- [ ] Kabar Islam dan Kajian tetap menampilkan fallback saat offline.
- [ ] Jadwal sholat dan kiblat tetap memakai kota tersimpan saat offline.

## Setelah uji
- [ ] Perbaiki temuan, naikkan `versionCode`, upload AAB baru ke track yang sama.
- [ ] Jika tidak ada temuan: promoting ke **Production** (gradual rollout dulu).
