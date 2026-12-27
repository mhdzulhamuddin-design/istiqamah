# Jenis Iklan yang Cocok untuk Istiqamah

Catatan: saat ini **AdMob sudah dihapus** dan aplikasi berjalan tanpa iklan.
Dokumen ini untuk perencanaan bila iklan akan diaktifkan kembali.

## Prinsip untuk aplikasi ibadah
Aplikasi ini dipakai saat membaca Al-Qur'an, shalat, dan mengingat adzan.
Iklan **tidak boleh mengganggu khusyuk**, tidak boleh muncul di tengah bacaan
atau adzan, dan tidak boleh memicu klik tidak sengaja (pelanggaran kebijakan
Google Play).

## Rekomendasi per format

| Format | Cocok? | Penempatan yang aman | Catatan |
|---|---|---|---|
| **Banner** | ✅ Sangat cocok | Bawah kartu Beranda, bawah halaman Semua Fitur, bawah daftar Kajian | Paling tidak mengganggu; pendapatan rendah tapi stabil. Jangan menutup navigasi bawah. |
| **Native (in-feed)** | ✅ Sangat cocok | Di antara kartu Beranda atau daftar doa/kajian, mengikuti gaya `ModernCard` | Menyatu dengan desain, CTR lebih baik; butuh layout adapter tambahan. |
| **Interstitial** | ⚠️ Terbatas | Setelah aksi selesai (check-in berhasil / shalat ditandai / pindah surah), **dengan batas frekuensi** | eCPM tinggi. Wajib ada jeda minimum (mis. 1–2× per hari) dan tombol tutup jelas. |
| **Rewarded (imbuhan)** | ✅ Paling ramah pengguna | Opsional: buka tema tambahan, gaya widget tambahan, ekspor cadangan | Pengguna **memilih** menonton; eCPM tertinggi & risiko komplain paling rendah. |
| **App Open** | ⚠️ Hati-hati | Hanya saat aplikasi dibuka dari latar belakang setelah jeda ≥ 15 menit | Mudah dianggap mengganggu pada aplikasi ibadah harian. Dulu sempat dipakai, lalu dihapus. |
| **Pop-up / non-skippable saat adzan atau pembacaan** | ❌ Jangan | — | Merusak pengalaman & berisiko pelanggaran kebijakan. |

## Urutan prioritas bila diaktifkan kembali
1. **Banner + Native** sebagai fondasi (aman, mapan).
2. **Rewarded** untuk fitur opsional (tanpa memaksa).
3. **Interstitial** dengan *frequency cap* ketat di momen transisi selesai, bukan saat membaca.
4. **App Open** hanya bila benar-benar diperlukan, dengan jeda minimal.

## Syarat teknis & kebijakan saat mengaktifkan kembali
- Pakai **ID AdMob produksi asli** (App ID + unit ID), bukan ID uji.
- Tambah kembali `google_mobile_ads`, manifest `APPLICATION_ID`, inisialisasi
  `MobileAds.instance.initialize()`, dan nonaktifkan iklan di debug (`!kDebugMode`).
- Perbarui **Data safety**: *Aplikasi berisi iklan = Ya*, *ID iklan dikumpulkan = Ya*.
- Perbarui **Kebijakan Privasi** (bagian AdMob & pihak ketiga) dan **Content rating**
  — saat ini keduanya menyatakan **tidak ada iklan**, jadi wajib diubah sebelum
  iklan tayang.
- Pasang **UMP / consent form** bila menargetkan pengguna EEA/UK.
- Beri batas frekuensi, hindari area klik tidak sengaja dekat tombol shalat/check-in,
  dan jangan pernah menampilkan iklan saat notifikasi adzan aktif.
