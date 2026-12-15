# Panduan Lengkap GitHub Pages — Istiqamah

Panduan ini menyiapkan dua URL publik untuk Play Console:
- kebijakan privasi,
- penghapusan akun.

Semua file statis sudah ada di `store/web/`, workflow sudah ada di
`.github/workflows/deploy-pages.yml`. Yang perlu dilakukan hanya push ke GitHub
dan mengaktifkan Pages.

---

## Langkah 0 — Prasyarat
1. Punya akun GitHub: https://github.com
2. Git terpasang (sudah terdeteksi: `git version 2.45.1.windows.1`).
3. Disarankan memakai **GitHub CLI** untuk login:
   ```powershell
   winget install --id GitHub.cli
   gh auth login
   ```
   Ikuti prompt: pilih **GitHub.com → HTTPS → Login with web browser**.
   Alternatif tanpa CLI: buat **Personal Access Token** di
   `GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)`
   dengan scope `repo`, lalu pakai token itu sebagai kata sandi saat push.

---

## Langkah 1 — Buat repository kosong di GitHub
1. Buka https://github.com/new
2. Isi:
   - **Repository name**: mis. `istiqamah` (bebas).
   - **Description**: `Istiqamah — aplikasi Al-Qur'an dan pengingat ibadah`.
   - Pilih **Public** (GitHub Pages gratis hanya untuk repo public; repo private
     butuh GitHub Pro/Team).
   - **Jangan** centang "Add a README", ".gitignore", atau license — biarkan
     benar-benar kosong agar tidak perlu *merge* histori.
3. Klik **Create repository**.
4. Salin URL repo, misalnya:
   ```
   https://github.com/namauser/istiqamah.git
   ```

---

## Langkah 2 — Inisialisasi git di folder proyek
Buka PowerShell lalu jalankan baris demi baris:

```powershell
cd C:\xampp\htdocs\quranku
git init
git remote add origin https://github.com/namauser/istiqamah.git
git branch -M main
```

Ganti `namauser/istiqamah` dengan URL repo kamu.

Kalau kamu **terlanjur** membuat README/LICENSE di GitHub saat Langkah 1,
tambahkan sebelum push:

```powershell
git pull origin main --allow-unrelated-histories
```

---

## Langkah 3 — Cek apa yang akan masuk repo (penting)
```powershell
git add .
git status
```

Perhatikan:
- `android/key.properties` dan `*.jks` **tidak boleh** muncul — sudah diblokir
  `.gitignore`.
- `build/`, `.dart_tool/`, dan `test/golden/` juga tidak ikut.
- Yang harus terlihat di antaranya:
  - `store/web/index.html`
  - `store/web/privacy/index.html`
  - `store/web/hapus-akun/index.html`
  - `store/web/.nojekyll`
  - `.github/workflows/deploy-pages.yml`
  - `firebase.json`, `firestore.rules`, `storage.rules`

Kalau ada file sensitif yang muncul, jangan lanjut. Hapus dari indeks:
```powershell
git restore --staged nama_file
```

---

## Langkah 4 — Commit & push
```powershell
git commit -m "Initial release 1.0.0 - Play Store assets and docs"
git push -u origin main
```

Saat push pertama, GitHub akan meminta kredensial:
- dengan GitHub CLI: sudah login, langsung jalan;
- tanpa CLI: username = username GitHub, password = **Personal Access Token**
  (bukan password akun).

---

## Langkah 5 — Aktifkan GitHub Pages
1. Buka repo di GitHub.
2. Masuk ke **Settings → Pages** (di menu kiri, bagian *Code and automation*).
3. Pada **Build and deployment**:
   - **Source**: pilih **GitHub Actions**.
4. Klik **Save** bila ada tombolnya.

---

## Langkah 6 — Jalankan deploy
Workflow akan otomatis jalan saat push pertama karena menyentuh `store/web/**`.
Untuk memastikan / menjalankan manual:

1. Buka tab **Actions** di repo.
2. Di sidebar kiri pilih workflow **Deploy GitHub Pages**.
3. Klik tombol **Run workflow** → pilih branch `main` → **Run workflow**.
4. Tunggu sampai berstatus hijau ✓ (biasanya 30–90 detik).

Kalau gagal, klik job yang merah lalu baca log. Penyebab umum ada di bagian
Troubleshooting di bawah.

---

## Langkah 7 — Cek URL
Setelah deploy hijau, buka:

```
https://<USER>.github.io/<REPO>/privacy/
https://<USER>.github.io/<REPO>/hapus-akun/
https://<USER>.github.io/<REPO>/
```

Contoh kalau username `namauser` dan repo `istiqamah`:
```
https://namauser.github.io/istiqamah/privacy/
https://namauser.github.io/istiqamah/hapus-akun/
```

Kalau repo bernama `namauser.github.io` (repo khusus user site), URL-nya:
```
https://namauser.github.io/privacy/
https://namauser.github.io/hapus-akun/
```

Pastikan halaman terbuka dan tombol/tautan di dalamnya berfungsi.

---

## Langkah 8 — Masukkan ke Play Console
1. Buka Play Console → aplikasi **Istiqamah** → **App content**.
2. **Privacy policy** → masukkan URL halaman privasi.
3. **Data safety** → bagian *Data deletion* → masukkan URL halaman penghapusan
   akun (ditanyakan juga apakah tersedia tautan web, jawab **Yes**).
4. Simpan.

Gunakan URL dengan slash di akhir (`/privacy/`, `/hapus-akun/`), bukan `index.html`.

---

## Mengubah isi nanti
Cukup edit file di `store/web/`, lalu:

```powershell
cd C:\xampp\htdocs\quranku
git add store/web
git commit -m "Update kebijakan privasi"
git push
```

Workflow akan deploy otomatis. Tidak perlu menyentuh Play Console lagi selama
URL-nya sama.

---

## Troubleshooting

| Masalah | Penyebab | Solusi |
|---|---|---|
| Tab Actions tidak ada / workflow tidak muncul | File `.github/workflows/deploy-pages.yml` belum ter-push | Pastikan file ada di repo (bukan di `.gitignore`), lalu push ulang |
| Job gagal: `Resource not accessible by integration` | Izin workflow kurang | Settings → Actions → General → Workflow permissions → pilih **Read and write permissions**, centang **Allow GitHub Actions to create and approve pull requests**, simpan, jalankan ulang |
| `Get Pages site failed ... Not Found` di langkah **Configure Pages** | Pages belum diaktifkan | Workflow sudah memakai `enablement: true` agar aktif otomatis; pastikan juga Settings → Pages → Source = GitHub Actions |
| 404 setelah deploy | Source Pages bukan GitHub Actions, atau URL salah | Settings → Pages → Source = GitHub Actions; cek nama repo di URL (huruf besar/kecil) |
|branch `master`, bukan `main` | Git lokal memakai nama lama | `git branch -M main` lalu `git push -u origin main` |
| Push ditolak `non-fast-forward` | Repo sudah punya commit | `git pull origin main --allow-unrelated-histories` lalu push lagi |
| Akses GitHub Pages private kosong | Repo private butuh paket berbayar | Pakai repo **Public** |
| Halaman putih / tautan rusak | Salin file bukan folder `index.html` | Pastikan struktur `store/web/privacy/index.html` dan `store/web/hapus-akun/index.html` |

---

## Catatan keamanan
- Jangan pernah commit `android/key.properties`, `*.jks`, token GitHub, atau
  `firebase.json` yang berisi kredensial layanan (file ini hanya konfigurasi,
  aman, tapi tetap cek isinya).
- `.gitignore` di proyek sudah menutup `android/key.properties` dan `*.jks`.
- File `store/firestore_rules.txt` dan `storage.rules` boleh dipublikasikan — aturan
  keamanan memang boleh dibaca siapa pun; yang tidak boleh bocor adalah kunci.
- `test/golden/` sengaja tidak ikut repo, jadi `tool/refresh_screenshots.py`
  hanya bisa dijalankan di mesin yang punya golden lokal. Screenshot yang sudah
  jadi di `store/` tetap ikut ter-push.
