# Hosting Kebijakan Privasi & Penghapusan Akun via GitHub Pages

Alternatif selain Firebase Hosting. Tidak perlu server sendiri; cukup repo GitHub.

> Panduan langkah demi langkah yang lebih rinci (termasuk troubleshoot):
> `store/github_pages_detail.md`.

## Yang sudah disiapkan
- `store/web/index.html` — halaman indeks berisi tautan ke dua dokumen.
- `store/web/privacy/index.html` — kebijakan privasi.
- `store/web/hapus-akun/index.html` — permintaan penghapusan akun.
- `store/web/.nojekyll` — mencegah GitHub mengabaikan berkas khusus.
- `.github/workflows/deploy-pages.yml` — workflow deploy otomatis.

## Langkah
1. Inisialisasi & push ke GitHub (branch `main`):
   ```powershell
   git init
   git remote add origin https://github.com/<USER>/<REPO>.git
   git add .
   git commit -m "Initial release"
   git branch -M main
   git push -u origin main
   ```
2. Di GitHub: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Buka tab **Actions**, pilih workflow **Deploy GitHub Pages**, klik **Run workflow**
   (atau cukup push perubahan ke `store/web/` agar otomatis jalan).
4. Setelah selesai, halaman hidup di:
   - `https://<USER>.github.io/<REPO>/privacy/`
   - `https://<USER>.github.io/<REPO>/hapus-akun/`
   - `https://<USER>.github.io/<REPO>/`

   Kalau repo bernama sama dengan username (`<USER>.github.io`), URL-nya
   `https://<USER>.github.io/privacy/` dan `https://<USER>.github.io/hapus-akun/`.

## Di Play Console
Masukkan URL di atas pada:
- **App content → Privacy policy** → URL kebijakan privasi.
- **Data safety → Data deletion** → URL penghapusan akun.

## Catatan
- `firebase.json` masih berisi rewrite `/privacy` dan `/hapus-akun`; rewrite itu
  hanya berlaku untuk Firebase Hosting. Di GitHub Pages pakai URL dengan `/`
  akhir seperti di atas.
- Perubahan isi dokumen cukup di-edit lalu di-push; workflow akan deploy ulang.
- Jangan simpan `android/key.properties` atau kredensial lain ke repo.
