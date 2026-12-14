# Kebijakan Privasi - Istiqamah

Tanggal berlaku: 14 Desember 2026
Versi: 2.4

Perubahan dari versi 2.3: fitur Masjid Terdekat dan izin GPS sudah dihapus;
sinkronisasi cloud sekarang hanya untuk tanggal check-in dan jumlah bintang;
foto profil yang dipilih pengguna hanya tersimpan lokal; tautan penghapusan akun
berbasis web sudah tersedia.

---

## 1. Ringkasan

Istiqamah adalah aplikasi ibadah. **Aplikasi tetap berfungsi penuh tanpa akun
dan tanpa internet** untuk membaca Al-Qur'an, jadwal shalat, doa, dzikir,
panduan shalat, tasbih, dan kalender Hijriah.

Aplikasi ini **tidak memakai pelacak dan tidak mengumpulkan analitik
penggunaan**.

Aplikasi menampilkan iklan dari Google AdMob:

1. **Iklan banner** di bagian bawah beberapa halaman, dan di atas navigasi
   bawah pada empat tab utama.
2. **Iklan pembuka** yang muncul sebelum layar splash setiap kali aplikasi
   dibuka.

Iklan adalah pelengkap dan tidak pernah memblokasi isi aplikasi. Data yang
diproses pengumpul iklan dijelaskan di bagian 5.

Bila Anda memilih masuk, **hanya tanggal check-in dan jumlah bintang** yang
disimpan di akun Firebase Anda. Tanpa akun, bintang selalu 0 dan check-in tidak
tersedia.

---

## 2. Data yang disimpan di perangkat

Bila Anda tidak masuk, seluruh data berikut hanya ada di perangkat Anda dan
tidak dikirim ke server:

| Data | Isinya | Untuk apa |
|---|---|---|
| Penandaan ayat (bookmark) | Nomor surah dan ayat yang Anda tandai | Menampilkan daftar ayat yang ditandai |
| Riwayat kehadiran shalat | Tanggal, waktu shalat, dan status yang Anda tandai | Menghitung statistik kehadiran |
| Posisi baca terakhir | Surah, ayat, halaman, dan juz terakhir dibaca | Membuka kembali di tempat Anda berhenti |
| Riwayat bacaan | Surah, ayat, waktu, dan durasi membaca | Menampilkan riwayat dan target |
| Catatan tasbih | Jumlah hitungan dan target dzikir | Menampilkan progres tasbih |
| Kota yang dipilih | Nama kota dan koordinat dari daftar yang disertakan | Menghitung jadwal shalat dan arah kiblat |
| Setelan | Tema, ukuran font, kualitas audio, jadwal pengingat | Menyimpan preferensi Anda |
| Doa dan data Al-Qur'an terunduh | Berkas lokal untuk dibaca offline | Membaca tanpa internet |

Daftar kota disertakan di dalam aplikasi. **Aplikasi tidak memakai GPS** dan
tidak meminta izin lokasi.

---

## 3. Data yang dikirim ke server bila Anda masuk

Sinkronisasi hanya berjalan kalau Anda sudah masuk. Tanpa akun, tidak ada data
di atas yang keluar dari perangkat.

### 3.1 Data akun

| Data | Sumber | Untuk apa |
|---|---|---|
| Alamat surel | Anda, atau akun Google yang Anda pilih | Mengenali akun dan reset kata sandi |
| Nama profil | `displayName` akun Google, bila ada | Menyapa Anda di beranda |
| ID pengguna (UID) | Dibuat otomatis oleh Firebase | Memisahkan data antar pengguna |
| Foto dari akun Google | Bila Anda masuk dengan Google | Menampilkan avatar; tidak diunggah ke server kami |

Kata sandi tidak disimpan dalam bentuk yang bisa dibaca. Bila nama profil
kosong, aplikasi memakai bagian alamat surel sebelum tanda `@`.

### 3.2 Data aktivitas

Yang dikirim ke server **hanya**:

| Data | Isi per entri |
|---|---|
| Check-in | Tanggal `yyyy-MM-dd` di `users/{UID}/check_in/` |
| Bintang | Jumlah bintang pada dokumen `users/{UID}` |

Bookmark, posisi baca, riwayat bacaan, riwayat shalat, target harian, kota,
setelan, doa, dan Al-Qur'an terunduh **tidak** disinkronkan.

### 3.3 Foto profil

Foto yang Anda pilih dari galeri atau kamera **hanya disimpan di perangkat**
(direktori dokumen aplikasi). Aplikasi tidak mengunggahnya ke Firebase Storage
dan tidak mengubah `photoURL` akun. Avatar dari akun Google, bila tersedia,
hanya ditampilkan. Foto lokal bisa dihapus kapan saja dari pengaturan profil
dan ikut terhapus saat akun dihapus maupun saat data aplikasi dihapus.

---

## 4. Data yang TIDAK dikumpulkan

Aplikasi tidak mengumpulkan:

- lokasi presisi / GPS, riwayat perjalanan, atau koordinat dari perangkat;
- kontak, pesan, riwayat panggilan, berkas, atau catatan pribadi;
- mikrofon atau rekaman audio;
- analitik penggunaan dan pelaporan galat;
- informasi keuangan, kesehatan, ras, politik, atau orientasi.

Foto yang Anda pilih untuk profil juga tidak dikirim ke server; berkasnya
hanya ada di perangkat.

Pengecualian untuk iklan: Google AdMob dapat mengumpulkan ID iklan dan
identitas perangkat sesuai kebijakan Google. Pengguna dapat mematikan iklan
personalisasi di setelan Android.

---

## 5. Pihak ketiga

| Layanan | Data yang dikirim | Tujuan |
|---|---|---|
| Firebase Authentication | Surel, nama, UID | Akun dan masuk |
| Cloud Firestore | Tanggal check-in, jumlah bintang | Data akun antar perangkat |

| Google Sign-In | Surel dan nama saat Anda memilih masuk dengan Google | Akun |
| Aladhan API | Koordinat kota yang dipilih | Jadwal shalat |
| Islamic Network CDN | Permintaan berkas audio | Murottal |
| MyQuran API | Permintaan daftar doa | Doa online |
| YouTube / `i.ytimg.com` | Permintaan video dan thumbnail | Kajian |
| Google AdMob | ID iklan, tipe perangkat, versi OS | Iklan |

Seluruh lalu lintas memakai koneksi terenkripsi (HTTPS). Aturan Firestore
membatasi akses hanya pada folder UID milik sendiri.

---

## 6. Menghapus data dan akun

### Di dalam aplikasi
Buka **Pengaturan -> Akun -> Hapus Akun**. Tindakan ini menghapus:

- akun Firebase Anda;
- dokumen `users/{UID}` beserta subkoleksinya, termasuk `bookmarks`,
  `progress`, `history`, `prayerLogs`, dan `check_in`;
- foto profil lokal yang Anda pilih (berkas di perangkat).

Penghapusan tidak bisa dibatalkan.

### Lewat web
Permintaan penghapusan juga bisa diajukan tanpa aplikasi terpasang melalui
halaman **Penghapusan Akun** di situs resmi aplikasi. Kirim alamat surel akun
ke `appistiqamah@gmail.com` bila memerlukan bantuan.

### Data lokal
Keluar dari akun tidak menghapus data lokal. Untuk menghapus seluruh data
perangkat, hapus data aplikasi lewat Setelan Android atau uninstall aplikasi.

---

## 7. Cadangan data

Anda dapat membuat berkas cadangan sendiri lewat **Pengaturan -> Cadangan
Data**. Berkas disimpan di perangkat dan Anda yang menentukan tempat
penyimpannya. Android juga dapat menyalin data aplikasi bila Pencadangan Google
aktif; pengaturan itu dikendalikan sistem, bukan aplikasi.

---

## 8. Izin yang diminta

| Izin | Alasan |
|---|---|
| Notifikasi | Waktu shalat, adzan, dan pengingat |
| Layar penuh | Menampilkan adzan saat perangkat terkunci |
| Alarm tepat waktu | Notifikasi shalat tepat waktu; ada fallback bila ditolak |
| Layanan latar belakang media | Murottal tetap berbunyi saat aplikasi ditutup |
| Bangun setelah reboot | Memulihkan jadwal notifikasi |
| Getaran | Isyarat saat adzan |
| Internet | Jadwal shalat, doa, murottal, kajian, akun, dan iklan |
| Kamera | Opsional, hanya untuk foto profil yang tersimpan lokal |

Aplikasi **tidak** meminta izin lokasi, mikrofon, atau kontak.

---

## 9. Anak

Aplikasi tidak dirancang untuk anak di bawah 13 tahun dan tidak mengumpulkan
informasi pribadi yang dapat diidentifikasi dari anak.

---

## 10. Perubahan kebijakan

Jika kebijakan diubah, tanggal berlaku pada halaman ini diperbarui. Perubahan
besar diberi tahu melalui aplikasi.

---

## 11. Kontak

Pertanyaan mengenai kebijakan privasi: **appistiqamah@gmail.com**.

---

## Lampiran - bukti teknis

| Klaim | Lokasi kode |
|---|---|
| Tidak ada GPS / izin lokasi | `AndroidManifest.xml` tidak memuat `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` |
| Data server hanya check-in dan bintang | `CheckInService`, `StarService` |
| Foto profil hanya lokal | `FotoProfilService`, direktori dokumen aplikasi |
| Izin dan kebijakan ini | `store/data_safety_answers.md`, `store/justifikasi_izin.md` |
| Halaman web publik | `store/web/privacy/`, `store/web/hapus-akun/` |

Berkas ini dibuat dari dokumen markdown di proyek. Jalankan
`powershell -File tool\md_ke_html.ps1` untuk memperbaruinya.
Hak cipta 2026.
