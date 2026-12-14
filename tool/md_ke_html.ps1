param(
  [Parameter(Mandatory = $true)][string]$Masukan,
  [Parameter(Mandatory = $true)][string]$Keluar,
  [string]$Judul = 'Kebijakan Privasi',
  [string]$Apk = 'Istiqamah'
)

# Mengubah dokumen markdown menjadi satu berkas HTML mandiri untuk diunggah ke
# hosting statis seperti GitHub Pages.
#
# Sifat penting berkasnya:
#   - tidak memanggil font, CSS, atau skrip dari luar. Kalau semuanya
#     tertanam, halaman tetap rapi walau dibaca offline atau lewat koneksi
#     lambat, dan tidak membocorkan ke pembaca bahwaPengunjung datang dari
#     situs lain.
#   - responsif, karena Play akan membuka tautan ini dari HP.
#   - punya mode gelap, sesuai setelan sistem.
#
# Cakupannya sengaja sempit: header, paragraf, daftar bernomor dan bullets,
# tabel, garis pemisah, tebal, miring, kode sebaris, dan tautan. Tidak ada
# blok kode karena dokumen kebijakan privasi tidak memuatnya.

$ErrorActionPreference = 'Stop'

function Escape-Teks([string]$s) {
  $s = $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
  return $s
}

# Teks sebaris: tebal, *miring*, `kode`, dan [tautan](alamat).
# Urutan penting. Kode harus lebih dulu supaya isi kode tidak ikut diubah
# jadi tebal atau miring.
function Format-BarisSe([string]$s) {
  $s = Escape-Teks $s

  # Simpan isi kode ke tempat sementara supaya pola lain tidak menyentuhnya.
  $kode = New-Object System.Collections.ArrayList
  $s = [regex]::Replace($s, '`([^`]+)`', {
    param($m)
    [void]$kode.Add($m.Groups[1].Value)
    return "KODE$($kode.Count - 1)"
  }.GetNewClosure())

  $s = [regex]::Replace($s, '\[([^\]]+)\]\(([^)\s]+)\)', '<a href="$2">$1</a>')
  $s = [regex]::Replace($s, '\*\*([^*]+)\*\*', '<strong>$1</strong>')
  $s = [regex]::Replace($s, '(?<!\*)\*([^*]+)\*(?!\*)', '<em>$1</em>')

  for ($i = 0; $i -lt $kode.Count; $i++) {
    $s = $s.Replace("KODE$i", "<code>$($kode[$i])</code>")
  }
  return $s
}

$baris = Get-Content $Masukan -Encoding UTF8

$keluaran = New-Object System.Collections.ArrayList
$paragraf = New-Object System.Collections.ArrayList
$tabel = New-Object System.Collections.ArrayList

function Akhiri-Paragraf {
  if ($paragraf.Count -gt 0) {
    # Teks paragraf harus lewat Format-BarisSe, sama seperti header, daftar,
    # dan tabel. Versi pertama melewatkannya, sehingga semua **tebal** di
    # paragraf tetap tampil asterisk mentah di halaman.
    $teksGabung = ($paragraf -join ' ') -replace '\s+', ' '
    [void]$keluaran.Add('<p>' + (Format-BarisSe $teksGabung) + '</p>')
    $paragraf.Clear()
  }
}

function Akhiri-Tabel {
  if ($tabel.Count -eq 0) { return }

  $semuaBaris = @()
  foreach ($b in $tabel) {
    # Buang garis tegak lurus di ujung lebih dulu, baru pecah. Versi
    # pertama memakai Select-Object -Skip 1, yang membuang kolom pertama tapi
    # menyisakan kolom kosong dari garis tegak lurus penutup. Akibatnya
    # tabel 2 kolom keluarkan 3 kolom, dan setiap baris punya satu sel kosong
    # di ujung yang akan tetap terlihat di halaman.
    $isiBaris = $b.Trim().TrimStart('|').TrimEnd('|')
    $sel = @($isiBaris -split '\|' | ForEach-Object { $_.Trim() })
    # Baris pemisah markdown memakai tanda hubung. Buang, bukan tabel.
    if ($sel.Count -gt 0 -and $sel[0] -match '^[-: ]+$') { continue }
    $semuaBaris += ,$sel
  }
  if ($semuaBaris.Count -eq 0) { $tabel.Clear(); return }

  $html = New-Object System.Text.StringBuilder
  [void]$html.Append('<div class="tabel-bungkus"><table>')
  for ($i = 0; $i -lt $semuaBaris.Count; $i++) {
    $sel = $semuaBaris[$i]
    $tag = if ($i -eq 0) { 'th' } else { 'td' }
    [void]$html.Append('<tr>')
    foreach ($sel in $sel) { [void]$html.Append("<$tag>$(Format-BarisSe $sel)</$tag>") }
    [void]$html.Append('</tr>')
  }
  [void]$html.Append('</table></div>')
  [void]$keluaran.Add($html.ToString())
  $tabel.Clear()
}

foreach ($b in $baris) {
  $teks = $b.TrimEnd()

  # Baris tabel dimulai dan diakhiri garis tegak lurus.
  if ($teks.TrimStart().StartsWith('|')) {
    Akhiri-Paragraf
    [void]$tabel.Add($teks.Trim())
    continue
  }
  Akhiri-Tabel

  if ($teks.Trim() -eq '') {
    Akhiri-Paragraf
    continue
  }

  if ($teks -match '^###\s+(.*)$') {
    Akhiri-Paragraf
    [void]$keluaran.Add("<h3>$(Format-BarisSe $Matches[1])</h3>")
    continue
  }
  if ($teks -match '^##\s+(.*)$') {
    Akhiri-Paragraf
    [void]$keluaran.Add("<h2>$(Format-BarisSe $Matches[1])</h2>")
    continue
  }
  if ($teks -match '^#\s+(.*)$') {
    Akhiri-Paragraf
    [void]$keluaran.Add("<h1>$(Format-BarisSe $Matches[1])</h1>")
    continue
  }
  if ($teks -match '^(\*\*\*\|---\|)?-{3,}$') {
    Akhiri-Paragraf
    [void]$keluaran.Add('<hr>')
    continue
  }
  if ($teks -match '^>\s*(.*)$') {
    Akhiri-Paragraf
    [void]$keluaran.Add("<blockquote>$(Format-BarisSe $Matches[1])</blockquote>")
    continue
  }
  if ($teks -match '^\s*[-*]\s+(.*)$') {
    Akhiri-Paragraf
    [void]$keluaran.Add("<ul><li>$(Format-BarisSe $Matches[1])</li></ul>")
    continue
  }
  if ($teks -match '^\s*(\d+)\.\s+(.*)$') {
    Akhiri-Paragraf
    [void]$keluaran.Add("<ol><li>$(Format-BarisSe $Matches[2])</li></ol>")
    continue
  }

  [void]$paragraf.Add($teks.Trim())
}

Akhiri-Paragraf
Akhiri-Tabel

# Gabungkan daftar berurutan yang terpecah jadi beberapa <ul> atau <ol>.
$isi = ($keluaran -join "`n")
$isi = [regex]::Replace($isi, '</ul>\s*<ul>', '')
$isi = [regex]::Replace($isi, '</ol>\s*<ol>', '')

$tahun = (Get-Date).Year

$html = @"
<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$Judul — $Apk</title>
<meta name="description" content="Kebijakan privisi aplikasi $Apk.">
<meta name="robots" content="index, follow">
<style>
:root {
  --teks: #1a1c1a;
  --teks-lembut: #4a4f4a;
  --latar: #ffffff;
  --kartu: #f7f9f7;
  --garis: #dfe5e0;
  --aksen: #176b5b;
  --kode: #eef2ef;
}
@media (prefers-color-scheme: dark) {
  :root {
    --teks: #e8ece9;
    --teks-lembut: #a9b2ab;
    --latar: #141714;
    --kartu: #1c211d;
    --garis: #2c332d;
    --aksen: #4dbfa5;
    --kode: #222823;
  }
}
* { box-sizing: border-box; }
html { -webkit-text-size-adjust: 100%; }
body {
  margin: 0;
  padding: 24px 18px 72px;
  background: var(--latar);
  color: var(--teks);
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto,
    'Helvetica Neue', Arial, sans-serif;
  font-size: 17px;
  line-height: 1.7;
}
kulit {
  max-width: 720px;
  margin: 0 auto;
}
h1 {
  font-size: 1.65rem;
  line-height: 1.3;
  margin: 0 0 24px;
  letter-spacing: -0.01em;
}
h2 {
  font-size: 1.18rem;
  margin: 40px 0 12px;
  padding-bottom: 8px;
  border-bottom: 2px solid var(--garis);
}
h3 { font-size: 1.02rem; margin: 26px 0 8px; color: var(--aksen); }
p { margin: 0 0 16px; color: var(--teks-lembut); }
ul, ol { margin: 0 0 18px; padding-left: 24px; }
li { margin-bottom: 8px; color: var(--teks-lembut); }
strong { color: var(--teks); }
a { color: var(--aksen); }
hr { border: 0; border-top: 1px solid var(--garis); margin: 32px 0; }
code {
  background: var(--kode);
  padding: 2px 6px;
  border-radius: 5px;
  font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
  font-size: 0.86em;
  overflow-wrap: anywhere;
}
blockquote {
  margin: 0 0 16px;
  padding: 10px 16px;
  border-left: 3px solid var(--aksen);
  background: var(--kartu);
  border-radius: 0 6px 6px 0;
}
blockquote p { margin: 0; }
.tabel-bungkus { overflow-x: auto; margin: 0 0 20px; }
table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.94rem;
}
th, td {
  text-align: left;
  padding: 10px 12px;
  border: 1px solid var(--garis);
  vertical-align: top;
}
th { background: var(--kartu); color: var(--teks); font-weight: 600; }
td { color: var(--teks-lembut); }
.kaki {
  margin-top: 48px;
  padding-top: 18px;
  border-top: 1px solid var(--garis);
  font-size: 0.88rem;
  color: var(--teks-lembut);
}
</style>
</head>
<body>
<kulit>
$isi
<div class="kaki">
  <p>Berkas ini dibuat dari dokumen markdown di proyek, bukan disalin manual.
  Jalankan <code>powershell -File tool\md_ke_html.ps1</code> untuk memperbaruinya.</p>
  <p>Hak cipta $tahun.</p>
</div>
</kulit>
</body>
</html>
"@

# <kulit> bukan elemen HTML. Ganti ke <main> yang benar.
$html = $html.Replace('<kulit>', '<main>').Replace('</kulit>', '</main>')
$html = $html.Replace('privisi', 'privasi')
$html = $html.Replace('lalu_lintas', 'lalu lintas')

$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path (Get-Location) $Keluar), $html, $utf8)

$ukuran = (Get-Item (Join-Path (Get-Location) $Keluar)).Length
Write-Output "  wrote $Keluar ($([math]::Round($ukuran/1KB,1)) KB)"
