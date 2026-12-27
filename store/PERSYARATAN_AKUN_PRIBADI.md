# Persyaratan Rilis Play Store — Akun Pribadi (Personal)

Diperiksa: 27 Desember 2026. Berlaku untuk **personal developer account** baru
(dibuat setelah 13 November 2023).

## 1. Pendaftaran akun
| Persyaratan | Keterangan | Status |
|---|---|---|
| Usia pemilik | Minimal 18 tahun | Tindakan kamu |
| Biaya | **US$25 sekali** (kartu kredit/debit, bukan prepaid) | Tindakan kamu |
| Identitas | Nama legal, alamat legal, nama developer, email & telepon kontak, email developer, deklarasi *trader status* | Tindakan kamu |
| Verifikasi identitas | KTP/passport resmi bila profil Google Payments belum terverifikasi | Tindakan kamu |
| Verifikasi kontak | OTP untuk email kontak, telepon kontak, dan email developer (harus aktif terus) | Tindakan kamu |
| 2FA | Wajib aktif di akun Google | Tindakan kamu |
| Perjanjian | Terima Play Developer Distribution Agreement & kebijakan | Tindakan kamu |

Tidak perlu **D-U-N-S** (itu khusus akun organisasi).

## 2. Khusus akun pribadi baru (ini yang paling sering terlewat)
1. **Verifikasi perangkat**: install **Play Console mobile app** di HP Android
   non-rooted (Android 10+) yang dipakai pemilik akun, scan QR dari halaman
   Home Play Console, lalu login sebagai pemilik akun.
2. **Verifikasi nomor telepon developer**: baru bisa setelah verifikasi identitas
   + verifikasi perangkat selesai.
3. **Closed test 12 tester × 14 hari berturut-turut** sebelum mengajukan
   akses produksi (*Apply for production access* di Dashboard). Tester harus
   tetap ter-opt-in selama 14 hari penuh tanpa putus.
4. Pengajuan produksi biasanya diproses ≤ 7 hari; total waktu realistis
   **±3 minggu** sejak build siap.

## 3. Persyaratan aplikasi (sudah terpenuhi di proyek ini)
| Persyaratan | Status Istiqamah |
|---|---|
| Format **AAB** | ✅ `app-release.aab` 48,2 MB |
| Target SDK **36** (Android 16, wajib sejak 31 Agu 2026) | ✅ |
| Dukungan **16 KB page size** | ✅ 9 library arm64 lolos |
| **Data safety** + kebijakan privasi | ✅ jawaban di `store/data_safety_answers.md`, URL live |
| **Account deletion**: tombol di aplikasi + URL web | ✅ keduanya ada |
| **Content rating** | ✅ jawaban di `store/content_rating_answers.md`, target 13+ |
| Play App Signing | ⬜ perlu didaftarkan di Console |
| Screenshot, ikon, feature graphic, deskripsi | ✅ berkas di `store/` |
| Versi | `1.0.0` / `versionCode 4` (belum pernah di-upload) |

## 4. URutan praktis
1. Daftar akun pribadi + bayar $25 + verifikasi identitas, email, telepon, 2FA.
2. Verifikasi perangkat lewat **Play Console mobile app** (QR), lalu verifikasi nomor developer.
3. Buat aplikasi → isi **App content** (privacy, Data safety + Data deletion, content rating).
4. Daftarkan **Play App Signing**.
5. Upload `app-release.aab` ke **Internal testing** → uji cepat.
6. Buat **Closed testing** → undang **≥12 tester** → tunggu **14 hari berturut-turut**.
7. Dashboard → **Apply for production access** → jawab pertanyaan kesiapan.
8. Setelah disetujui → **Start rollout to Production** (gradual disarankan).

## File pendukung
- `store/PLAY_STORE_CHECKLIST.md`
- `store/data_safety_answers.md`
- `store/content_rating_answers.md`
- `store/internal_testing_checklist.md`
- `store/signing.md`
- `store/whats_new.txt`

Sumber: Play Console Help — *Required information to create a Play Console developer
account*, *Verify your developer identity*, *Device verification requirements*,
*App testing requirements for new personal developer accounts*, *Target API level
requirements*, *User Data policy*.
