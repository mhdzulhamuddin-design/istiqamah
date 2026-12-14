# Membuat aset untuk Play Store dari aset yang sudah ada di proyek.
#
# Yang dihasilkan:
#   store/play_store_icon_512.png      512x512, wajib untuk listing
#   store/feature_graphic_1024x500.png 1024x500, banner listing
#   store/screenshot_*.png              screenshot telepon
#
# Jalankan:  powershell -File tool\buat_aset_store.ps1

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$akar = Split-Path -Parent $PSScriptRoot
$logo = Join-Path $akar 'assets\images\logo_quranku.png'
$keluar = Join-Path $akar 'store'
if (-not (Test-Path $keluar)) { New-Item -ItemType Directory -Path $keluar | Out-Null }

# Warna diambil dari tema aplikasi agar tidak menyimpang dari tampilan.
$hijau = [System.Drawing.Color]::FromArgb(23, 107, 91)    # #176B5B
$emas  = [System.Drawing.Color]::FromArgb(212, 175, 55)   # #D4AF37
$krem  = [System.Drawing.Color]::FromArgb(248, 246, 240)  # #F8F6F0

# Font diambil dari salinan Roboto di test/golden/fonts supaya teks yang
# digambar sama persis dengan yang tampil di aplikasi, bukan font bawaan
# Windows yang bentuknya berbeda.
$fontRegular = Join-Path $akar 'test\golden\fonts\roboto-regular.ttf'
$fontBold = Join-Path $akar 'test\golden\fonts\roboto-bold.ttf'

function New-Font([string]$path, [float]$ukuran, [System.Drawing.FontStyle]$gaya) {
    $koleksi = New-Object System.Drawing.Text.PrivateFontCollection
    $koleksi.AddFontFile($path)
    return New-Object System.Drawing.Font($koleksi.Families[0], $ukuran, $gaya, [System.Drawing.GraphicsUnit]::Pixel)
}

# ---------------------------------------------------------------------------
# 1. Ikon 512x512
#
# Play Store memakai 512x512 PNG dan akan memotongnya sendiri jadi berbagai
# bentuk. Karena itu logo dibuat memenuhi seluruh kotak: sudutnya diisi hijau,
# bukan dibiarkan transparan. Kalau dibiarkan transparan, sudutnya akan
# tampak putih atau abu-abu di sebagian perangkat.
# ---------------------------------------------------------------------------
$src = [System.Drawing.Image]::FromFile($logo)
$ikon = New-Object System.Drawing.Bitmap 512, 512, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($ikon)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.Clear($hijau)
$g.DrawImage($src, 0, 0, 512, 512)
$g.Dispose()
$src.Dispose()

$ikon.Save((Join-Path $keluar 'play_store_icon_512.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$ikon.Dispose()
Write-Host "  ikon 512x512              -> store\play_store_icon_512.png"

# ---------------------------------------------------------------------------
# 2. Feature graphic 1024x500
#
# Banner listing Play Store. Wajib 1024x500, dan Google memotong tepinya
# Depending pada perangkat, jadi teks penting tidak boleh menyentuh tepi.
# ---------------------------------------------------------------------------
$lebar = 1024
$tinggi = 500
$banner = New-Object System.Drawing.Bitmap $lebar, $tinggi, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($banner)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

# Latar gradien diagonal, warna tema yang sama dengan header aplikasi.
$gradien = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.Point 0, 0),
    (New-Object System.Drawing.Point $lebar, $tinggi),
    $hijau,
    ([System.Drawing.Color]::FromArgb(14, 75, 64)))
$g.FillRectangle($gradien, 0, 0, $lebar, $tinggi)

# Cahaya lembut di kanan atas supaya tidak terasa rata.
# PathGradientBrush butuh GraphicsPath, bukan Ellipse. Ellipse tidak ada
# sebagai tipe terpisah di System.Drawing.
$lingkaran = New-Object System.Drawing.Drawing2D.GraphicsPath
$lingkaran.AddEllipse((New-Object System.Drawing.Rectangle 700, -160, 620, 620))
$lingkaranBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush($lingkaran)
$lingkaranBrush.CenterPoint = New-Object System.Drawing.Point(1010, 150)
$lingkaranBrush.CenterColor = [System.Drawing.Color]::FromArgb(38, 255, 255, 255)
$lingkaranBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
$g.FillEllipse($lingkaranBrush, 700, -160, 620, 620)

# Logo di kiri, dibulatkan diameternya supayabentuknya sama persis dengan ikon.
$cx = 240
$cy = 250
$diameterLogo = 300
$logoBitmap = New-Object System.Drawing.Bitmap $diameterLogo, $diameterLogo, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$lg = [System.Drawing.Graphics]::FromImage($logoBitmap)
$lg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$lg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$lg.Clear($hijau)
$src = [System.Drawing.Image]::FromFile($logo)
$lg.DrawImage($src, 0, 0, $diameterLogo, $diameterLogo)
$lg.Dispose()
$src.Dispose()

# Logo digambar apa adanya. Berkas aslinya sudah berbentuk persegi
# membulat dengan sudut transparan, jadi tidak perlu pemotongan lingkaran
# seperti pada ikon, dan hasilnya persis sama dengan ikon aplikasi.
$g.DrawImage($logoBitmap, $cx - $diameterLogo / 2, $cy - $diameterLogo / 2)

# Teks: nama aplikasi besar, lalu tagline.
$judulFont = New-Font $fontBold 96 ([System.Drawing.FontStyle]::Bold)
$subFont = New-Font $fontRegular 34 ([System.Drawing.FontStyle]::Regular)

$putih = [System.Drawing.Color]::White
$putihLembut = [System.Drawing.Color]::FromArgb(205, 255, 255, 255)

$formatJudul = New-Object System.Drawing.StringFormat
$formatJudul.Alignment = [System.Drawing.StringAlignment]::Near

$g.DrawString('Istiqamah', $judulFont, (New-Object System.Drawing.SolidBrush $putih),
    (New-Object System.Drawing.PointF 430, 165), $formatJudul)
$g.DrawString('Konsisten dalam ibadah, setiap hari', $subFont,
    (New-Object System.Drawing.SolidBrush $putihLembut),
    (New-Object System.Drawing.PointF 436, 275), $formatJudul)

$banner.Save((Join-Path $keluar 'feature_graphic_1024x500.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$banner.Dispose()
$logoBitmap.Dispose()
Write-Host "  feature graphic 1024x500  -> store\feature_graphic_1024x500.png"

# ---------------------------------------------------------------------------
# 3. Screenshot dari pratinjau yang sudah ada di test\golden
#
# Play Store meminta screenshot telepon minimal 320x320 dan maksimal 3840px,
# dengan rasio tinggi minimal 2:1 supaya tidak dipotong di halaman listing.
# Pratinjau di test\golden diambil pada lebar logis 384px, jadi diperbesar 3
# kali untuk menghasilkan 1152x2496 yang masuk kategori 2:1.
# ---------------------------------------------------------------------------
$pasangan = @(
    @{ dari = 'semu_fitur.png';      ke = 'screenshot_01_semua_fitur.png' },
    @{ dari = 'panduan_bacaan.png';  ke = 'screenshot_02_panduan.png' },
    @{ dari = 'panduan_atas.png';    ke = 'screenshot_03_panduan_atas.png' },
    @{ dari = 'chip_sholat_berikutnya.png'; ke = 'screenshot_04_beranda.png' },
    @{ dari = 'ornamen_masjid.png';  ke = 'screenshot_05_kartu.png' },
    @{ dari = 'backup_atas.png';     ke = 'screenshot_06_cadangan.png' }
)

$folderGolden = Join-Path $akar 'test\golden'
$skala = 3
foreach ($p in $pasangan) {
    $sumber = Join-Path $folderGolden $p.dari
    if (-not (Test-Path $sumber)) {
        Write-Host "  lewati (tidak ada): $($p.dari)"
        continue
    }
    $gambar = [System.Drawing.Image]::FromFile($sumber)
    $lebarBaru = $gambar.Width * $skala
    $tinggiBaru = $gambar.Height * $skala
    $besar = New-Object System.Drawing.Bitmap $lebarBaru, $tinggiBaru
    $bg = [System.Drawing.Graphics]::FromImage($besar)
    # SmoothingMode hanya punya Default/HighSpeed/HighQuality/None/AntiAlias.
    # HighQualityBicubic itu milik InterpolationMode, jadi jangan tertukar.
    $bg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $bg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $bg.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $bg.DrawImage($gambar, 0, 0, $lebarBaru, $tinggiBaru)
    $bg.Dispose()
    $gambar.Dispose()
    $besar.Save((Join-Path $keluar $p.ke), [System.Drawing.Imaging.ImageFormat]::Png)
    $besar.Dispose()
    Write-Host ("  {0,-32} {1}x{2}" -f $p.ke, $lebarBaru, $tinggiBaru)
}

Write-Host ""
Write-Host "Selesai. Semua aset ada di folder store\."
