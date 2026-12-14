# Kebijakan Privasi — Istiqamah

Tanggal berlaku: 17 November 2026
Versi: 2.3

Perubahan dari versi 2.2: menambahkan penjelasan tentang hasil pencarian Masjid
Terdekat terakhir yang disimpan di perangkat dan kedaluwarsa setelah 30 hari,
agar daftar masjid masih bisa ditampilkan saat internet bermasalah.

Anda wajib membaca ulang dokumen ini dan memastikan isinya sesuai kenyataan
sebelum menerbitkannya. Lebih sedikit klaim lebih aman daripada klaim yang
salah.

---

## 1. Ringkasan

Istiqamah adalah aplikasi ibadah. **Aplikasi ini tetap berfungsi penuh tanpa
akun dan tanpa internet** untuk membaca Al-Qur'an, jadwal sholat, doa, dzikir,
dan Adzan.

Aplikasi ini **tidak memakai pelacak dan tidak mengumpulkan analitik
penggunaan**.

Sejak versi 2.1, aplikasi menampilkan iklan dari Google AdMob dalam tiga bentuk:

1. **Iklan banner di dalam isi halaman.** Muncul di bagian bawah halaman:
   Beranda, Bookmark, Riwayat Bacaan, Riwayat Sholat, Statistik Sholat, Doa
   (daftar bawaan dan daftar online), Panduan Sholat, Kalender Hijriah, Cadangan
   Data, Unduhan Murottal, Semua Fitur, Pusat Bantuan, dan Tentang Aplikasi.

2. **Iklan banner di atas tab navigasi.** Muncul melayang tepat di atas bar
   navigasi bawah pada empat tab utama: Beranda, Al-Qur'an, Jadwal Shalat, dan
   Lainnya. Iklan ini tetap terlihat saat Anda menggulir halaman.

3. **Iklan pembuka.** Iklan layar penuh yang muncul **sebelum** layar splash
   aplikasi, setiap kali aplikasi dibuka. Urutannya: iklannya tampil lebih
   dulu, dan setelah ditutup Anda baru melihat layar "Istiqamah" lalu halaman
   utama.

Kalau iklannya tidak bisa dimuat - jaringan mati atau layanan iklan sedang
gangguan - aplikasi tetap terbuka seperti biasa, dan layar splash langsung
tampil.

Iklan adalah pelengkap dan tidak pernah memblokir isi aplikasi. Data yang
diproses pengumpul iklan dijelaskan di bagian 5.6.

Bila Anda memilih masuk, data bacaan Anda ikut disinkronkan ke cloud agar bisa
dilanjutkan di perangkat lain. Data itu disimpan di proyek Firebase milik
pengembang, bukan di server Anda sendiri.

Fitur Masjid Terdekat dapat memakai lokasi GPS bila Anda mengizinkannya. Izin
ini opsional. Tanpa akun, data bacaan Anda tidak disinkronkan ke cloud, tetapi
fitur yang membutuhkan internet tetap mengirim permintaan yang diperlukan,
termasuk koordinat lokasi untuk mencari masjid.

---

## 2. Data yang disimpan di perangkat

Bila Anda tidak masuk, seluruh data berikut hanya ada di perangkat Anda dan tidak
dikirim ke mana pun:

| Data | Isinya | Untuk apa |
|---|---|---|
| Penandaan ayat (bookmark) | Nomor surah dan ayat yang Anda tandai | Menampilkan daftar ayat yang ditandai |
| Riwayat kehadiran sholat | Tanggal, waktu sholat, dan status yang Anda tandai | Menghitung statistik kehadiran |
| Posisi baca terakhir | Surah, ayat, halaman, dan juz terakhir dibaca | Membuka kembali di tempat Anda berhenti |
| Riwayat bacaan | Surah, ayat, waktu, dan durasi membaca | Menampilkan riwayat dan target |
| Catatan tasbih | Jumlah hitungan dan target dzikir | Menampilkan progres tasbih |
| Lokasi yang dipilih | Nama kota, lintang (latitude), dan bujur (longitude) dari daftar kota yang disertakan | Menghitung waktu sholat dan arah kiblat |
| Masjid favorit | Nama, alamat, koordinat, nomor telepon, dan situs masjid yang Anda simpan | Menampilkan daftar masjid favorit tanpa perlu mencari ulang |
| Hasil pencarian Masjid Terdekat terakhir | Koordinat pusat pencarian, radius, waktu pencarian, dan daftar masjid yang ditemukan | Menampilkan hasil terakhir saat internet bermasalah |
| Setelan | Tema, ukuran font, kualitas audio, jadwal pengingat | Menyimpan preferensi Anda |

Daftar kota berisi sekitar 450 kota **dan disertakan di dalam aplikasi**. Kota
itu tetap dipakai untuk jadwal sholat dan arah kiblat.

Fitur Masjid Terdekat dapat meminta izin lokasi GPS. Izin ini **opsional** dan
hanya diminta saat Anda membuka fitur tersebut. Bila diizinkan, aplikasi membaca
posisi saat itu untuk mencari masjid di sekitar Anda. Posisi GPS tidak disimpan
sebagai riwayat perjalanan. Yang disimpan adalah masjid yang Anda tandai sebagai
favorit serta hasil pencarian terakhir: koordinat pusat pencarian, radius, waktu,
dan daftar masjid yang ditemukan. Hasil terakhir itu disimpan di perangkat dan
kedaluwarsa setelah 30 hari, agar bisa ditampilkan saat internet bermasalah,
tidak dikirim ke server pengembang, dan ikut terhapus bila Anda menghapus data
aplikasi. Bila izin ditolak, fitur tetap memakai kota tersimpan sebagai pusat
pencarian.

Bila Anda masuk, empat baris pertama pada tabel di atas ikut disinkronkan. Jelaskan
rinciannya di bagian 3.

---

## 3. Data yang dikirim ke server bila Anda masuk

Sinkronisasi hanya berjalan kalau Anda sudah masuk. Tanpa masuk, tidak ada satu
pun data di atas yang keluar dari perangkat.

### 3.1 Data akun

| Data | Sumber | Untuk apa |
|---|---|---|
| Alamat surel | Anda, atau akun Google yang Anda pilih | Mengenali akun Anda dan mengirim tautan reset kata sandi |
| Nama profil | Akun Google, kalau Anda masuk dengan Google | Menampilkan sapaan di beranda, misalnya "Selamat pagi, Zulham" |
| ID pengguna (UID) | Dibuat otomatis oleh Firebase | Kunci pemisah data Anda dari data pengguna lain |

Aplikasi **tidak** membaca atau menyimpan foto profil Google. Aplikasi juga tidak
menyimpan kata sandi Anda dalam bentuk apa pun.

Bila Anda masuk dengan email dan kata sandi, nama profil kosong. Aplikasi memakai
bagian alamat surel sebelum tanda `@` sebagai pengganti nama.

### 3.2 Data yang ikut disinkronkan

Empat jenis data berikut dikirim ke cloud supaya bisa dilanjutkan di perangkat
lain. Semuanya **dibuat oleh aplikasi sendiri dari aktivitas Anda**, bukan data
yang Anda ketik bebas.

| Jenis | Isi per entri |
|---|---|
| Bookmark | Nomor surah, nomor ayat, waktu penandaan |
| Posisi baca terakhir | Nomor dan nama surah, nomor ayat, halaman, juz, waktu baca |
| Riwayat bacaan | Nomor dan nama surah, nomor ayat, halaman, juz, waktu baca, durasi membaca |
| Riwayat sholat | Tanggal, nama sholat, waktunya, status (sudah / batal / belum), waktu penandaan |

Aplikasi **tidak** mengirim isi Al-Qur'an, catatan pribadi bebas, atau audio yang
Anda dengarkan.

### 3.3 Di mana data itu disimpan

Data disimpan di layanan Cloud Firestore dari Google, pada proyek Firebase
milik pengembang, dengan struktur:

```
users/{UID}/bookmarks/...
users/{UID}/progress/...
users/{UID}/history/...
users/{UID}/prayerLogs/...
```

Aturan keamanan Firestore mengizinkan Anda membaca dan menghapus data **hanya**
pada folder milik UID Anda sendiri. Anda tidak bisa membaca folder UID orang
lain, dan tidak ada kode di aplikasi ini yang mencoba melakukannya.

---

## 4. Data yang TIDAK dikumpulkan

Aplikasi ini **tidak menyimpan riwayat lokasi GPS** dan **tidak** mengumpulkan:

- Foto profil, kamera, atau galeri Anda
- Analitik penggunaan dan pelaporan galat
- Contacts, berkas, atau catatan pribadi Anda
- Riwayat panggilan atau pesan

**Pengecualian untuk lokasi:** bila Anda mengizinkan lokasi untuk Masjid
Terdekat, koordinat saat ini dikirim ke OpenStreetMap melalui Overpass API dan
ke server tile OpenStreetMap untuk memenuhi permintaan fitur. Koordinat itu
diproses sementara dan tidak disimpan di server pengembang. Rinciannya ada di
bagian 5.7.

**Pengecualian untuk iklan:** Google AdMob, yang menampilkan iklan banner di
beberapa halaman, dapat mengumpulkan identifier perangkat dan ID iklan sesuai
kebijakan Google. Ini diperlukan supaya iklan yang ditampilkan relevan dan
tidak diulang terus. Anda bisa menonaktifkan iklan yang dipersonalisasi di
setelan perangkat Android Anda. Detailnya ada di bagian 5.6.

Aplikasi juga tidak memakai cookie atau pelacak pihak ketiga.

Satu hal yang perlu dijelaskan terbuka: ketika Anda memilih "Masuk dengan
Google", layar persetujuan Google dapat menampilkan nama dan alamat surel Anda.
Penjelasan itu muncul dari Google sendiri, dan Anda bisa menolak tanpa
mempengaruhi sisa aplikasi.

---

## 5. Data yang dikirim ke pihak ketiga

Selain Firebase di bagian 3, aplikasi ini menghubungi layanan pihak ketiga
berikut untuk menjalankan fiturnya.

### 5.1 Aladhan API — untuk jadwal sholat

- **Data yang dikirim:** koordinat kota yang Anda pilih (latitude dan longitude),
  serta stempel waktu
- **Tujuan:** menghitung waktu sholat
- **Dikendalikan oleh:** Aladhan
- **Alamat:** `api.aladhan.com`

Koordinat yang dikirim berasal dari daftar kota yang disertakan, bukan dari GPS
perangkat. Anda dapat menggantinya dengan memilih kota lain.

### 5.2 Islamic Network CDN — untuk audio murottal

- **Data yang dikirim:** permintaan atas berkas audio
- **Tujuan:** mengunduh dan memutar rekaman murottal Al-Qur'an
- **Dikendalikan oleh:** Islamic Network
- **Alamat:** `cdn.islamic.network`

### 5.3 MyQuran API — untuk kumpulan doa

- **Data yang dikirim:** permintaan atas daftar doa
- **Tujuan:** mengambil data doa
- **Dikendalikan oleh:** MyQuran
- **Alamat:** `api.myquran.com`

### 5.4 YouTube — untuk video kajian

- **Data yang dikirim:** permintaan atas thumbnail, dan pemutaran video melalui
  YouTube Player di dalam aplikasi
- **Tujuan:** menampilkan video kajian
- **Dikendalikan oleh:** Google / YouTube
- **Alamat:** `i.ytimg.com` dan `youtube.com`

Ketika Anda memutar video kajian, pemutar YouTube di dalam aplikasi dapat mengirim
data seperti alamat IP dan jenis peramban ke Google, **seperti umumnya terjadi
pada pemutar video YouTube di situs web mana pun**. Metadata tentang video apa
yang Anda tonton juga dapat diproses oleh Google.

### 5.5 Firebase Authentication dan Cloud Firestore — untuk akun dan sinkronisasi

- **Data yang dikirim:** data akun dan data sinkronisasi seperti tables pada bagian 3
- **Tujuan:** menyimpan akun Anda dan menyinkronkan data antar perangkat
- **Dikendalikan oleh:** Google
- **Alamat:** layanan Firebase (Authentication dan Cloud Firestore)

Data dikirim melalui koneksi terenkripsi.

### 5.6 Google AdMob — untuk iklan banner dan iklan pembuka

- **Data yang dikirim:** ID iklan, jenis perangkat, versi sistem operasi, dan tanda waktu
- **Tujuan:** menampilkan iklan yang relevan dan membatasi berapa kali iklan yang sama ditayangkan
- **Dikendalikan oleh:** Google
- **Alamat:** layanan AdMob (`com.google.android.gms.ads`)

Ada dua jenis iklan:

- **Iklan banner** — muncul sebagai banner di bagian bawah halaman yang
  disebutkan di bagian 1.
- **Iklan pembuka (App Open Ad)** — muncul sesaat setelah aplikasi dibuka.

Untuk iklan pembuka, aplikasi menampilkan iklannya **sebelum** layar splash
tampil. Urutannya: iklannya tampil lebih dulu, dan setelah ditutup Anda baru
melihat layar "Istiqamah" lalu halaman utama.

Iklan pembuka muncul **setiap kali aplikasi dibuka**, termasuk pembukaan
pertama setelah aplikasi dipasang dan setiap kali Anda menutup lalu membuka
kembali aplikasi. Bila Anda sebentar berpindah ke aplikasi lain lalu
kembali, iklan itu juga muncul kembali.

Kalau iklannya tidak bisa dimuat — jaringan mati atau layanan iklan sedang
gangguan — layar splash tetap tampil seperti biasa dan Anda langsung masuk ke
aplikasi.

Satu-satunya pengecualian: bila dua iklannya akan tayang dalam waktu kurang
dari 15 detik setelah tayangan sebelumnya, yang kedua dilewati. Itu hanya
terjadi kalau ada gangguan teknis, bukan karena dua pembukaan yang nyata.

Isi aplikasi tetap lengkap dan bisa dibaca tanpa iklan termuat.

Untuk pengguna di Eropa, Google meminta persetujuan sebelum memuat iklan yang dipersonalisasi. Aplikasi ini belum memasang SDK persetujuan (UMP), sehingga iklan yang ditampilkan untuk pengguna di wilayah itu **tidak dipersonalisasi**.

Anda bisa menonaktifkan iklan yang dipersonalisasi kapan saja lewat setelan iklan di perangkat Android Anda. Iklan tetap muncul, tapi tidak lagi disesuaikan dengan minat Anda.

### 5.7 OpenStreetMap — untuk Masjid Terdekat dan peta

- **Data yang dikirim:** koordinat pusat pencarian dan radius saat Anda membuka Masjid Terdekat; permintaan gambar peta saat peta ditampilkan
- **Tujuan:** mencari masjid di sekitar lokasi Anda dan menampilkan peta
- **Dikendalikan oleh:** OpenStreetMap Foundation dan penyedia tile OpenStreetMap
- **Alamat:** `overpass-api.de`, `overpass.kumi.systems`, dan `tile.openstreetmap.org`

Koordinat lokasi hanya dikirim bila Anda membuka fitur Masjid Terdekat. Bila
Anda memberikan izin lokasi, koordinat berasal dari GPS; bila tidak, koordinat
berasal dari kota yang sudah Anda pilih. Permintaan peta mengirim area peta yang
sedang dilihat dan alamat IP Anda, sebagaimana layanan peta online pada umumnya.
Pengembang tidak menyimpan koordinat atau riwayat permintaan peta di servernya
sendiri. Hasil pencarian terakhir disimpan di perangkat, bukan di server
pengembang, dan dipakai hanya untuk cadangan saat internet bermasalah. Server
OpenStreetMap dapat menyimpan log permintaan sesuai kebijakan privasi mereka.

### 5.8 Google Maps — saat Anda membuka rute

- **Data yang dikirim:** koordinat tujuan masjid yang Anda pilih
- **Tujuan:** membuka navigasi rute di aplikasi Google Maps
- **Dikendalikan oleh:** Google
- **Alamat:** `google.com/maps`

Aplikasi hanya membuka Google Maps setelah Anda menekan tombol rute. Setelah itu,
Google Maps berjalan sebagai aplikasi terpisah dan tunduk pada kebijakan privasi
Google.

---

## 6. Menghapus data dan menghapus akun

### Menghapus akun

Bila Anda masuk, buka **Pengaturan → Hapus Akun**. Tombol itu menghapus:

1. Seluruh dokumen di Firebase yang berada di folder UID Anda
2. Akun Firebase Anda, sehingga Anda tidak bisa masuk lagi dengan akun tersebut
3. Bookmark, riwayat bacaan, posisi baca, dan riwayat sholat yang ada di perangkat
   ini

Penghapusan tidak bisa dibatalkan dan tidak bisa dipulihkan dari backup perangkat.

Yang **tidak** dihapus: unduhan audio murottal, kota yang Anda pilih, dan setelan
aplikasi seperti tema dan ukuran font.

### Menghapus data lokal saja

Bila Anda hanya ingin keluar tanpa menghapus akun, gunakan **Keluar** di
Pengaturan. Data lokal Anda tetap ada dan akan ikut kembali begitu Anda masuk
lagi.

### Menghapus semuanya di perangkat

Menghapus aplikasi, atau menghapus data aplikasi lewat setelan Android,
menghapus seluruh data lokal termasuk berkas audio murottal.

### Menghapus berkas backup

Bila Anda pernah mengekspor cadangan, berkas itu tersimpan di tempat yang Anda
pilih sendiri. Hapus dari sana bila tidak dibutuhkan lagi.

### Menghapus akun dari luar aplikasi

Anda juga bisa meminta penghapusan dengan surel ke
**appistiqamah@gmail.com**. Sebutkan alamat surel akun Anda.

---

## 7. Cadangan data

Anda dapat membuat berkas cadangan sendiri melalui **Pengaturan → Cadangan
Data**. Berkas ini disimpan di perangkat Anda, dan Anda yang menentukan apakah
berkas tersebut dikirim ke tempat lain, misalnya ke surel atau penyimpanan awan.

Selain itu, bila Anda mengaktifkan Pencadangan Google di perangkat, Android dapat
menyalin data aplikasi ke akun Google Anda. Pengaturan ini dikendalikan oleh sistem
Android, bukan oleh aplikasi ini.

---

## 8. Izin yang diminta

| Izin | Alasan |
|---|---|
| Notifikasi | Menampilkan waktu sholat, adzan, dan pengingat yang Anda konfigurasi |
| Layar penuh (saat perangkat terkunci) | Menampilkan adzan yang sedang berbunyi |
| Alarm tepat waktu | Menampilkan notifikasi sholat tepat pada waktunya |
| Layanan latar belakang untuk media | Agar murottal tetap berbunyi saat Anda keluar dari aplikasi |
| Membangunkan kembali setelah perangkat dinyalakan | Memulihkan jadwal notifikasi setelah perangkat dinyalakan ulang |
| Getaran | Memberi getaran saat adzan berbunyi |
| Internet | Mengambil jadwal sholat, data doa, audio murottal, video kajian, data masjid, dan gambar peta |
| Lokasi (presisi dan perkiraan) | Mencari masjid di sekitar Anda. **Opsional**, hanya diminta saat membuka Masjid Terdekat; bila ditolak, aplikasi memakai kota tersimpan |

Aplikasi ini **tidak meminta** izin kamera, mikrofon, atau akses kontak. Izin
lokasi tidak diminta saat aplikasi dibuka dan tidak dipakai untuk jadwal sholat
atau kiblat, yang tetap memakai kota pilihan Anda.

---

## 9. Anak

Aplikasi ini tidak dirancang untuk anak di bawah 13 tahun dan tidak mengumpulkan
informasi pribadi yang dapat diidentifikasi dari anak.

Bila Anda menyerahkan perangkat kepada anak, fitur akun tetap perlu dilindungi
dengan cara Anda sendiri, misalnya dengan tidak menyimpan sesi masuk.

---

## 10. Perubahan kebijakan

Jika kebijakan ini diubah, aplikasi akan menampilkan tanggal berlaku yang baru di
layar ini. Perubahan besar akan diberi tahu melalui aplikasi sebelum berlaku.

---

## 11. Kontak

Untuk pertanyaan mengenai kebijakan privasi ini, hubungi kami lewat alamat surel
di bawah. Alamat yang sama dipakai di dalam aplikasi.

**Surel:** appistiqamah@gmail.com

---

## Lampiran — Bukti teknis

| Klaim | Lokasi kode |
|---|---|
| Tidak ada analitik maupun pelacak | Tidak ada dependensi tersebut di `pubspec.yaml` |
| Iklan banner AdMob | `lib/features/ads/banner_iklan.dart`, ID uji di `BannerIklan.idUji`, App ID di `android/app/src/main/AndroidManifest.xml` |
| GPS opsional untuk Masjid Terdekat | `lib/features/masjid/lokasi_service.dart`, `Geolocator.requestPermission` dan `getCurrentPosition`; izin di `android/app/src/main/AndroidManifest.xml` |
| Pencarian masjid lewat Overpass | `lib/features/masjid/masjid_service.dart`, endpoint `overpass-api.de` dan `overpass.kumi.systems` |
| Tile peta dari OpenStreetMap | `lib/features/masjid/masjid_terdekat_page.dart`, `TileLayer` dengan `tile.openstreetmap.org` |
| Rute diserahkan ke Google Maps | `lib/features/masjid/masjid_terdekat_page.dart`, `_bukaRute` |
| Hanya `displayName` dan `email` yang dibaca dari akun | `lib/features/home/home_page.dart`, fungsi `_namaPengguna` |
| Tidak ada akses foto profil | Tidak ada `photoURL` di seluruh `lib/` |
| Data yang disinkronkan persis empat koleksi itu | `lib/core/sync/sinkronisasi_service.dart`, header kelas |
| Penghapusan akun mencakup keempat koleksi itu | `lib/core/auth/hapus_akun.dart`, `koleksiDiketahui` |
| Aturan keamanan membatasi ke UID sendiri | `store/firestore_rules.txt` |
| Data lokal | Tabel `istiqamah_reading.db` dan `istiqamah_prayer.db`, serta SharedPreferences |
| Izin yang diminta | `Permission.notification` dan `Permission.scheduleExactAlarm` di `lib/main.dart`; izin lokasi Android diminta dari `lib/features/masjid/lokasi_service.dart` |
