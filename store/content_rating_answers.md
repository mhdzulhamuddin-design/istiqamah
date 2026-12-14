# Draf jawaban Content Rating — Istiqamah (`app.istiqamah.app`)

**Draf, belum diisi ke Play Console.** Anda yang memasukkan dan bertanggung
jawab atas isi.

Semua angka di bawah hasil hitung dari asset, bukan tebakan. Perintah yang
dipakai bisa diulang:

```
Get-ChildItem assets -Recurse -Filter quran_indonesia.json
# lalu regex dengan batas kata \b( ... )\b
```

---

## Ringkas: dua jawaban yang tidak boleh dijawab "Tidak"

Aplikasi ini memuat **Al-Qur'an lengkap dengan terjemahan**. Dua kategori
benar-benar ada di dalamnya, dan sama-sama dalam konteks **larangan**, bukan
pujian:

| Kategori | Jumlah | Contoh ayat |
|---|---|---|
| Alkohol | 8 | QS 4:43 "Janganlah kamu mendekati salat, ketika kamu dalam keadaan mabuk" |
| Judi | 4 | QS 2:219 "tentang khamah dan judi... dosanya lebih besar daripada manfaatnya" |

Menjawab "Tidak" pada dua kategori ini berarti menyangkal isi aplikasi sendiri.
Play bisa membandingkan deklarasi dengan isi aplikasi, dan ketidaksesuaian bisa
menjadi alasan penolakan atau penghapusan listing.

---

## Klasifikasi konten

Play menanyakan soal **penggambaran** (gambar, video, animasi) dan **rujukan**
(penyebutan dalam teks). Aplikasi ini tidak punya gambar atau video sendiri
selain ikon dan ornamen vektor. Jadi hampir semua kategori berubah menjadi soal
**rujukan dalam teks**, bukan penggambaran.

### 1. Kekerasan, darah, atau adegan menakutkan

| Pilihan | Isian |
|---|---|
| **Ada rujukan** | **YA** |

**Bukti:** 90 ayat menyebut kata `membunuh`, `terbunuh`, `menewaskan`, `perang`,
atau `tempur`. Contoh nyata dari asset:

> QS 91:14 "mereka menyembelihnya, karena itu Tuhan membinasakan mereka karena dosa"

> QS 104:5 "Sekali-kali tidak! Pasti dia akan dilemparkan ke dalam (neraka)"

Tidak ada gambar atau video kekerasan. Seluruhnya narasi teks dalam Al-Qur'an,
termasuk cerita dan kidab tentang akhirat.

### 2. Seksual atau telanjang

| Pilihan | Isian |
|---|---|
| **Ada rujukan** | **YA**, sangat terbatas |

**Bukti:** tepat 1 ayat, QS 11:81, yang menyebut perbuatan kaum Luth. Tidak
ada gambar, tidak ada deskripsi eksplisit.

Kalau tersedia pilihan bertingkat, pilih yang **terendah** yang masih jujur.

### 3. Bahasa kasar

| Pilihan | Isian |
|---|---|
| **Tidak ada** | **YA** |

**Bukti:** nol kata kasar di seluruh teks UI buatan sendiri. Terjemahan
menggunakan bahasa Indonesia baku. Yang muncul cuma kata seperti "kafir",
"neraka", dan "azab" — itu istilah keagamaan, bukan bahasa kasar.

### 4. Zat terkontrol (alkohol, tembakau, obat)

| Pilihan | Isian |
|---|---|
| **Ada rujukan** | **YA** |

**Bukti:** 8 ayat. Rokok dan tembakau: **nol**. Narkotika ilegal: **nol**.

Semua rujukan alkohol justru ayat yang **melarangnya**, termasuk QS 4:43 yang
menyebut mabuk tidak boleh mendekati salat.

### 5. Judi

| Pilihan | Isian |
|---|---|
| **Ada rujukan** | **YA** |

**Bukti:** 4 ayat. QS 2:219 menjelaskan judi itu dosa besar. QS 5:90 menyebut
minuman keras dan judi sekali lagi. Aplikasi ini tidak punya fitur
perjudian sama sekali.

### 6. Konten yang dibuat pengguna

| Pertanyaan | Jawaban |
|---|---|
| Pengguna dapat membuat konten dan membagikannya? | **TIDAK** |
| Pengguna dapat berinteraksi atau bertukar konten? | **TIDAK** |
| Ada moderasi konten pengguna? | tidak berlaku |
| Ada pelaporan konten yang tidak pantas? | tidak berlaku |

Tidak ada fitur unggah, komentar, atau obrolan sama sekali.

### 7. Berbagi lokasi

| Pertanyaan | Jawaban |
|---|---|
| Aplikasi membagikan lokasi saat ini ke pengguna lain? | **TIDAK** |

Aplikasi tidak memakai GPS dan tidak meminta izin lokasi. Pengguna memilih kota
dari daftar yang disertakan; koordinat kota dikirim ke layanan Aladhan untuk
menghitung jadwal shalat. Data itu tidak dikirim ke pengguna lain, sehingga
tidak termasuk definisi "berbagi lokasi" pada kuestioner.

### 8. Pembelian digital dan iklan

| Pertanyaan | Jawaban |
|---|---|
| Ada pembelian dalam aplikasi? | **TIDAK** |
| Ada penjualan digital? | **TIDAK** |
| Aplikasi berisi iklan? | **YA** |
| Aplikasi memakai ID iklan atau ID pelacak? | **YA** |

Aplikasi memakai Google Mobile Ads (AdMob) untuk iklan banner dan iklan
pembuka. ID iklan memang dikumpulkan - itu memang gunanya AdMob.

Tidak ada SDK pembelian atau pembayaran digital.

### 9. Akses internet dan data pengguna

| Pertanyaan | Jawaban | Catatan |
|---|---|---|
| Akses internet tanpa batas? | **Perlu Anda putuskan** | Lihat catatan di bawah |
| Akses tanpa batas ke data pengguna seperti berkas? | **TIDAK** | Tidak ada |
| Aplikasi adalah aplikasi berita? | **TIDAK** | Ada rubrik Kabar Islam dari RSS, tetapi bukan aplikasi berita dan tidak menyediakan peramban terbuka |
| Aplikasi terkait COVID-19? | **TIDAK** | Tidak ada |

### Catatan tentang akses internet

Aplikasi ini memutar video kajian memakai pemutar YouTube di dalam aplikasi,
yang memuat halaman web di dalam WebView. Pertanyaan "akses internet tanpa
batas" pada dasarnya menanyakan apakah aplikasi dapat menjelajah web terbuka.

Rekomendasi: jawab **TIDAK**, karena aplikasi tidak menyediakan alamat web
yang bisa diketik pengguna dan tidak menampilkan peramban. Tapi ini yang paling
layak Anda periksa sendiri, karena kalau ada SDK yang menampilkan webview
terbuka, jawabannya berubah.

---

## Target umur

Play menanyakan kelompok umur yang disasar, dari 5 tahun ke atas.

### Rekomendasi: pilih mulai **13 tahun**

Alasannya:

1. Aplikasi mengandalkan pengguna membaca sendiri, jadi bukan aplikasi untuk anak
   kecil.
2. Isi Al-Qur'an memuat rujukan alkohol, judi, kekerasan, dan seks. Opting in ke
   Families Policy menuntut persyaratan yang lebih ketat dari pada yang perlu diambil di sini,
   dan Families sendiri tidak mengizinkan rujukan alkohol dan judi.
3. Rating akhir boleh lebih tinggi dari 13 tahun. Itu wajar untuk
   aplikasi keagamaan, dan tidak merugikan Anda.

**Jangan** pilih semua kelompok umur untuk memperoleh lebih banyak, karena itu
menarik risiko kebijakan yang tidak perlu diambil.

---

## Ringkasan isian

```
Kekerasan / darah / adegan menakutkan    Ada rujukan (teks, tanpa gambar)
Seksual atau telanjang                    Ada rujukan (1 ayat, tanpa gambar)
Bahasa kasar                              Tidak ada
Zat terkontrol                            Ada rujukan (alkohol, konteks larangan)
Judi                                      Ada rujukan (konteks larangan)
Konten buatan pengguna                    Tidak ada
Berbagi lokasi                            Tidak ada
Pembelian digital                         Tidak ada
Iklan                                     Ada (iklan banner dan iklan pembuka)
ID iklan / pelacak                        Ada (dikumpulkan oleh Google AdMob)
Target umur                               13 ke atas
```

---

## Catatan yang bisa menggagalkan rating, di luar isian di atas

1. **Angka catatan kaki masih terlihat di teks.** 214 dari 6236 ayat memuat
   nomor catatan kaki yang menempel di dalam kalimat, misalnya QS 2:3
   "menginfakkan6) sebagian". Ini bukan-isu content rating, tapi ini yang
   terlihat oleh pengguna dan membuat teks terbaca rusak. Perlu diperbaiki di
   kode, bukan di formulir.
2. **Font mungkin tidak punya glyph untuk beberapa huruf.** Asset memuat 142
   huruf Latin Extended (`U+1E25`, `U+1E6D`, `U+1E93`, `U+1E63`, `U+1E61`)
   yang dipakai untuk transliterasi. Kalau font tidak punya glyph-nya, pengguna
   melihat kotak kosong. Perlu diperiksa di perangkat nyata.
