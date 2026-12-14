# Jawaban Data Safety — Istiqamah (`app.istiqamah.app`)

Diperbarui: 13 Desember 2026. Isi ini menggantikan draf lama yang masih
menyebut Masjid Terdekat, GPS, OpenStreetMap/Google Maps, dan sinkronisasi
bookmark/riwayat. Semua klaim di bawah berasal dari audit kode saat ini.

## Pertanyaan pembuka
- **Apakah aplikasi mengumpulkan atau membagikan data pengguna?** **YA**
- **Apakah data dienkripsi saat transit?** **YA** — seluruh lalu lintas HTTPS.
- **Apakah pengguna bisa meminta penghapusan data?** **YA** — tombol di aplikasi
  dan halaman web `https://<DOMAIN>/hapus-akun`.
- **Apakah aplikasi berisi iklan?** **YA** — banner AdMob dan iklan pembuka.
- **Apakah memakai ID iklan/pelacak?** **YA** — Google AdMob.
- **Families Policy?** Tidak.

## Data yang dikumpulkan

| Kategori Play | Dicentang | Sifat | Tujuan | Diproses sementara |
|---|---|---|---|---|
| Personal info — Email address | YA | Wajib, dikumpulkan | Manajemen akun, fitur aplikasi | Tidak |
| Personal info — Name | YA | Opsional, dikumpulkan | Fitur aplikasi (sapaan di Beranda) | Tidak |
| Personal info — User ID | YA | Wajib, dikumpulkan | Manajemen akun, fitur aplikasi | Tidak |
| Photos & video — Photos | TIDAK | Foto profil yang dipilih hanya tersimpan lokal, tidak dikirim | - | - |
| Location — Approximate location | YA | Opsional, dikumpulkan | Fitur aplikasi (jadwal shalat) | Ya |
| App activity — In-app interactions | YA | Opsional, dikumpulkan | Fitur aplikasi | Tidak |
| Device or other IDs — Advertising ID / Device ID | YA | Dikumpulkan (oleh Google) | Iklan | Tidak |

### Email
Dipakai Firebase Authentication untuk membuat akun, mengenali pengguna, dan
reset sandi. Dikumpulkan, tidak dibagikan kepada pihak ketiga di luar Google
(Firebase adalah infrastruktur milik sendiri).

### Name
Diambil dari `displayName` akun Google bila tersedia. Boleh kosong; aplikasi
lalu memakai bagian sebelum `@` dari alamat surel.

### User ID
UID Firebase dipakai sebagai kunci pemisah data di Firestore.

### Photos
Foto yang dipilih lewat **Edit Profil → Ganti Foto** hanya disalin ke direktori
dokumen aplikasi dan dibaca dari perangkat. Aplikasi tidak mengunggahnya, tidak
menyimpan URL-nya di profil, dan tidak memakai Firebase Storage. Avatar dari
akun Google bila tersedia hanya ditampilkan, bukan dikumpulkan. Kamera bersifat
opsional (`android:required="false"`).

### Approximate location
Aplikasi **tidak memakai GPS** dan tidak meminta izin lokasi. Pengguna memilih
kota dari daftar yang disertakan; koordinat kota dikirim ke `api.aladhan.com`
untuk menghitung jadwal shalat, dipakai selama permintaan, lalu tidak disimpan
di server pengembang. Kategori Play: *approximate location*, dikumpulkan, tidak
dibagikan, diproses sementara, pilihan pengguna, tujuan *App functionality*.

### App activity
Yang dikirim ke server **hanya** bila pengguna masuk:
- tanggal check-in di `users/{uid}/check_in/{yyyy-MM-dd}`,
- jumlah bintang di `users/{uid}.bintang`.

Data lain tetap di perangkat: bookmark, posisi baca, riwayat bacaan, riwayat
shalat, target harian, kota, pengaturan tema/font, doa, dan Al-Qur'an terunduh.
Masuk akun bersifat opsional.

### Device/other IDs — ID iklan
Google Mobile Ads membaca ID iklan dan informasi perangkat untuk menampilkan
serta membatasi frekuensi iklan. Pengumpulannya dilakukan Google; pengguna
dapat mematikan personalisasi iklan di Setelan Android. Tujuan: **Iklan**.

## Tidak dicentang
Alamat/telepon, kontak, pesan, foto/video (foto profil yang dipilih hanya
lokal, tidak dikirim), audio, berkas/dokumen, riwayat pencarian (pencarian
Al-Qur'an lokal),
aplikasi terpasang, riwayat web, log galat/diagnostik, ras/etnis, politik,
orientasi seksual, kepercayaan agama (aplikasi hanya menampilkan naskah yang
sudah ada), informasi keuangan, kesehatan, dan **lokasi presisi**.

## Pihak ketiga

| Layanan | Data keluar | Kategori |
|---|---|---|
| Firebase Authentication | Surel, nama, UID | Personal info |
| Cloud Firestore | Tanggal check-in, jumlah bintang | App activity |

| Google Sign-In | Surel, nama | Personal info |
| Aladhan API | Koordinat kota pilihan | Approximate location |
| Google Mobile Ads | ID iklan, tipe perangkat, versi OS | Device/other IDs |
| YouTube / `i.ytimg.com` | Permintaan video & thumbnail | Bukan data pengguna |
| `cdn.islamic.network` | Berkas audio murottal | Bukan data pengguna |
| `api.myquran.com` | Daftar doa publik | Bukan data pengguna |

## Penghapusan akun dan data
1. **Dalam aplikasi:** Pengaturan → Akun → Hapus Akun. Menghapus akun Firebase,
   dokumen `users/{uid}` beserta subkoleksinya (`bookmarks`, `progress`,
   `history`, `prayerLogs`, `check_in`). Foto profil lokal ikut terhapus dari
   perangkat.
2. **Lewat web:** `https://<DOMAIN>/hapus-akun` — bisa dipakai tanpa aplikasi
   terpasang. URL ini dimasukkan ke kolom *Data deletion* di Play Console.

## Ringkasan isian Play Console
```
Mengumpulkan/membagikan data?        YA
Terenkripsi saat transit?             YA
Bisa minta penghapusan?               YA (in-app + web)
Berisi iklan?                         YA
Email / Name / User ID                CENTANG
Photos                                TIDAK (foto hanya lokal)
Approximate location                  CENTANG (diproses sementara)
Precise location                      TIDAK
App activity                          CENTANG
Device/other IDs                      CENTANG
Tujuan: App functionality, Account management, Ads (ID iklan saja)
```
