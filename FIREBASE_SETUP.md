# Panduan Firebase — Istiqamah

## Ringkasan yang harus aktif

| Layanan | Fungsi di aplikasi | Wajib? |
|---|---|---|
| Authentication — Email/Password | Masuk & ganti kata sandi | Ya |
| Authentication — Google | Masuk dengan akun Google | Ya |
| Cloud Firestore | Sinkron bookmark, riwayat, statistik | Ya |
| Cloud Storage | Foto profil tersinkron lintas perangkat | **Tidak — opsional** |
| Analytics | Tidak dipakai | Tidak |

**Data tetap:**
```
Package name : app.istiqamah.app
SHA-1        : 2bae2acf8f5658ffc1e773c7cb9e24ad8767c6d7
Region       : asia-singapore
```

**Metode pembayaran: LEWATI.** Paket Spark (gratis) sudah cukup.
Kalau muncul halaman "Payment Information Verification", tutup saja.

> Project sudah ada? Lewati Langkah 1–3, langsung ke Langkah 4.

---

## Langkah 1 — Buat project

1. Buka https://console.firebase.google.com
2. Klik **Add project**
3. Nama project: `istiqamah`
4. Google Analytics: **matikan**
5. **Create project** → **Continue**

## Langkah 2 — Daftarkan app Android

1. Di halaman project, klik ikon Android (`</>`)
2. Package name: `app.istiqamah.app`
3. SHA-1: `2bae2acf8f5658ffc1e773c7cb9e24ad8767c6d7`
4. **Register app**
5. **Download google-services.json**
6. **Next** → **Next** → **Continue to console**

## Langkah 3 — Taruh file konfigurasi

Salin hasil download ke:

```
C:\xampp\htdocs\quranku\android\app\google-services.json
```

## Langkah 4 — Aktifkan Authentication

1. Menu kiri: **Build** → **Authentication** → **Get started**
2. Tab **Sign-in method**
3. Klik **Email/Password** → **Enable** → **Save**
4. Klik **Google** → **Enable**
   - Project support email: pilih email Anda
   - **Save**

## Langkah 5 — Aktifkan Firestore

1. Menu kiri: **Build** → **Firestore Database**
2. **Create database**
3. Region: **asia-singapore**
4. **Start in test mode** → **Enable**

## Langkah 6 — Aktifkan Cloud Storage (OPSIONAL, bisa dilewati)

Langkah ini **boleh dilewati**. Tanpa Storage, foto profil tetap tersimpan di
perangkat dan seluruh fitur lain berjalan normal. Storage hanya dipakai kalau
ingin foto yang sama muncul di HP lain.

Jika dilewati, tidak perlu mengisi verifikasi pembayaran apa pun.

1. Menu kiri: **Build** → **Storage**
2. **Get started**
3. Region: **asia-singapore** (sama dengan Firestore)
4. **Start in test mode** → **Enable**
5. Buka tab **Rules**
6. Hapus isi default, tempel seluruh isi file `storage.rules` dari root proyek
7. **Publish**

Isi `storage.rules` membatasi pengguna hanya bisa menulis
`profile_photos/<uid>.jpg` miliknya sendiri, maksimal 2 MB, dan hanya JPEG.

Alternatif lewat Firebase CLI (setelah `firebase login` & `firebase use <project-id>`):

```
firebase deploy --only storage
```

### Kalau tombol **Get started** Storage tidak bisa diklik

Coba berurutan:

1. **Selesaikan verifikasi pembayaran.**
   Walaupun paketnya Spark (gratis), Firebase sering menahan pembuatan bucket
   kalau banner *Payment Information Verification* masih menggantung. Isi datanya,
   lalu refresh console. Tidak akan ada tagihan selama tetap di Spark.

2. **Aktifkan API yang diperlukan.**
   Buka https://console.cloud.google.com/apis/library dan aktifkan:
   - *Cloud Storage for Firebase API* → `firebasestorage.googleapis.com`
   - *Cloud Storage JSON API* → `storage.googleapis.com`
   Tunggu 1–2 menit lalu refresh halaman Storage.

3. **Samakan region dengan Firestore.**
   Kalau Firestore sudah dibuat di `asia-southeast1` (Singapore), Storage
   harus memakai region yang sama. Kalau beda, bucket baru akan ditolak.

4. **Cek peran akun.**
   Akun yang dipakai harus **Owner** atau **Editor** di project tersebut.

5. **Coba browser lain / mode incognito**, atau logout lalu login ulang.

6. **Alternatif terakhir:** buat bucket manual di
   https://console.cloud.google.com/storage/browser → **Create bucket**,
   lalu kembali ke Firebase → Storage. Pastikan region `asia-southeast1`.

Kalau semua gagal, sertakan pesan galat persis yang muncul supaya bisa
ditelusuri lebih lanjut. Sementara itu aplikasi tetap berjalan: foto hanya
tersimpan lokal dan log menampilkan `FotoProfil: Storage belum tersedia`.

> Melewati Storage tidak ada efek negatif. Kode sudah dirancang fallback ke
> penyimpanan lokal: log akan menampilkan `FotoProfil: Storage belum tersedia`
> dan itu bukan galat.

## Langkah 7 — Tambahkan SHA-1 ke project

1. Ikon gir (⚙) → **Project settings**
2. Tab **Your apps** → pilih app Istiqamah
3. **Add fingerprint** → tempel `2bae2acf8f5658ffc1e773c7cb9e24ad8767c6d7`
4. **Save**

> SHA-1 ini untuk debug. Kalau build rilis memakai keystore lain, daftarkan juga
> SHA-1 rilis di tempat yang sama — kalau tidak, Google Sign-In gagal di APK rilis.

---

## Cara cek sudah benar

Jalankan aplikasi debug, lalu lihat logcat:

```
adb logcat -s flutter:I
```

Tanda sukses:
- `auth_service: masuk Google berhasil, uid=...` saat masuk dengan Google
- `FotoProfil: berhasil tersinkron ke Storage.` saat mengganti foto
- `Zona waktu notifikasi: Asia/Jakarta`

Tanda Storage belum benar:
- `FotoProfil GAGAL sinkron Storage: ... permission-denied`
  → aturan `storage.rules` belum di-publish, atau `uid` tidak cocok
- `FotoProfil: Storage belum tersedia` → Firebase Core gagal init, cek `google-services.json`

Uji lintas perangkat: ganti foto di HP A, masuk dengan akun sama di HP B → foto harus muncul.

---

## Trouble shooting

| Masalah | Penyebab & solusi |
|---|---|
| "Package name sudah dipakai" | App terdaftar di project lain. Pakai project yang sudah ada atau hapus daftar lama. |
| "SHA-1 tidak valid" | Pastikan tidak ada spasi di awal/akhir saat menempel. |
| `google-services.json` tidak muncul | Klik **Register app** dulu. |
| Firestore/Storage gagal dibuat | Region beda atau sesi habis. Coba lagi beberapa menit. Tunggu sampai status **Active**. |
| Google Sign-In gagal di perangkat | SHA-1 debug belum terdaftar (Langkah 7). |
| Foto tidak tersinkron | Storage belum aktif / aturan belum di-publish. Cek log `FotoProfil`. |
| `permission-denied` di Storage | Nama file harus `<uid>.jpg` dan aturan sudah di-publish. |

---

## Selesai

Bilang **"sudah"** — saya yang cek konfigurasi dan lanjut ke tahap berikutnya.
