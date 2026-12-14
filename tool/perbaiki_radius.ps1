<#
.SYNOPSIS
  Memulihkan baris yang rusak `BorderRadius.circular(AppRadius.)`.

.DESCRIPTION
  Sebuah skrip penggantian massal sebelumnya menulis nama token yang hilang,
  sehingga 129 baris menjadi tidak valid secara sintaks:

      BorderRadius.circular(AppRadius.)

  Skrip ini menetuskan nilai radius dari konteks widget di sekeliling baris
  tersebut, memakai skala design token yang sudah ada di lib/app/theme.dart:

      sm = 10   md = 14   lg = 18   xl = 24

  Nilai asli tidak dapat dipulihkan karena proyek ini tidak berada di bawah
  version control dan tidak ada salinan sumber di riwayat editor. Karena itu
  penentuan memakai aturan per jenis widget, bukan angka asal. Untuk border
  radius selisih beberapa piksel tidak terlihat, tetapi SEMUA situs tetap
  harus ditinjau lewat analyze, test, dan tangkapan layar di perangkat.

.PARAMETER Terapkan
  Tanpa parameter ini skrip hanya menampilkan rencana tanpa menulis berkas.

.EXAMPLE
  .\tool\perbaiki_radius.ps1
  .\tool\perbaiki_radius.ps1 -Terapkan
#>
[CmdletBinding()]
param(
  [switch]$Terapkan
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$enc = New-Object System.Text.UTF8Encoding($false)
$patternRusak = 'AppRadius\.(?!\w)'

# Menentukan nilai radius dari konteks widget.
# $lines = seluruh baris berkas, $i = indeks baris yang rusak.
function Get-Bucket {
  param([string[]]$Lines, [int]$i)

  # Jendela struktural jauh ke atas untuk mencari widget induk.
  $mulai = [Math]::Max(0, $i - 30)
  $luas = ($Lines[$mulai..$i]) -join "`n"

  # Jendela dekat: atribut yang menempel pada baris yang sama.
  $mulaiDekat = [Math]::Max(0, $i - 6)
  $dekat = ($Lines[$mulaiDekat..$i]) -join "`n"

  # Tombol dicek lebih dulu. Dialog sering memuat tombol di dalam action-nya,
  # dan tombol itu tetap memakai radius tombol, bukan radius dialog.
  if ($dekat -match 'styleFrom') {
    return 'md'
  }

  # Kolom pencarian dan input lain.
  if ($dekat -match 'OutlineInputBorder|InputDecoration') {
    return 'md'
  }

  # Snackbar mengambang jauh lebih kecil dari dialog.
  if ($dekat -match 'SnackBarBehavior') {
    return 'md'
  }

  # Sheet dan dialog adalah permukaan besar yang muncul dari bawah atau atas.
  if ($luas -match 'BottomSheet|AlertDialog|showDialog|showModalBottomSheet') {
    return 'xl'
  }

  # Logo splash lebarnya 200, jadi sudutnya boleh lebih besar.
  if ($dekat -match 'ClipRRect' -and $dekat -match 'width:\s*200') {
    return 'xl'
  }

  # Baris daftar memakai radius menengah supaya tidak bersaing dengan ikon.
  if ($luas -match 'ListTile') {
    return 'md'
  }

  # Kartu dan InkWell mengikuti radius kartu.
  if ($luas -match '\bCard\b') { return 'lg' }
  if ($luas -match 'InkWell\(') { return 'lg' }

  # Potongan gambar (thumbnail, logo, grafik).
  if ($dekat -match 'ClipRRect') { return 'lg' }

  # Panel bergradasi secara visual adalah blok besar.
  if ($dekat -match 'LinearGradient|colors:\s*\[') { return 'lg' }

  # Wadah berpermukaan kartu (warna permukaan, bukan aksen).
  if ($dekat -match 'darkSurface|scheme\.surface|colorScheme\.surface') {
    return 'lg'
  }

  # Lencana dan chip: padding kecil, jadi radius kecil.
  if ($dekat -match 'EdgeInsets\.all\((\d+)\)') {
    $n = [int]$Matches[1]
    if ($n -le 13) { return 'sm' }
    return 'lg'
  }
  if ($dekat -match 'EdgeInsets\.symmetric\([^)]*\)') {
    $sym = $Matches[0]
    $angka = [regex]::Matches($sym, '(\d+)') | ForEach-Object { [int]$_.Groups[1].Value }
    if ($angka.Count -gt 0 -and ($angka | Measure-Object -Minimum).Minimum -le 13) {
      return 'sm'
    }
    return 'lg'
  }

  # Tinggi yang sempit, misalnya kolom pencarian atau baris filter.
  if ($dekat -match 'height:\s*(3[0-9]|4[0-9])\b') { return 'sm' }

  # Nilai bawaan yang paling sering dipakai di aplikasi ini.
  return 'lg'
}

$rencana = New-Object System.Collections.ArrayList
$berkas = @{}

foreach ($f in (Get-ChildItem lib -Recurse -Filter *.dart)) {
  $lines = [System.IO.File]::ReadAllLines($f.FullName, [System.Text.Encoding]::UTF8)
  $ubah = $false

  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -notmatch $patternRusak) { continue }
    $bucket = Get-Bucket -Lines $lines -i $i
    $baru = [regex]::Replace($lines[$i], 'AppRadius\.(?!\w)', "AppRadius.$bucket")
    [void]$rencana.Add([pscustomobject]@{
      File   = $f.FullName.Replace("$root\", '')
      Baris  = $i + 1
      Token  = $bucket
      Cuplikan = $lines[$i].Trim()
    })
    $lines[$i] = $baru
    $ubah = $true
  }

  if ($ubah) { $berkas[$f.FullName] = $lines }
}

Write-Output ''
Write-Output "=== RENCANA: $($rencana.Count) baris, $($berkas.Count) berkas ==="
Write-Output ''
$rencana | Group-Object -Property Token | Sort-Object Name | ForEach-Object {
  Write-Output ("  AppRadius.{0,-4} {1,4} situs" -f $_.Name, $_.Count)
}
Write-Output ''
Write-Output '=== rincian per berkas ==='
foreach ($g in ($rencana | Group-Object -Property File | Sort-Object Name)) {
  $tokens = ($g.Group | Group-Object -Property Token | Sort-Object Name |
    ForEach-Object { "$($_.Name)x$($_.Count)" }) -join ' '
  Write-Output ("  {0,-58} {1,3} situs  [{2}]" -f $g.Name, $g.Count, $tokens)
}

if (-not $Terapkan) {
  Write-Output ''
  Write-Output 'Mode rencana. Jalankan dengan -Terapkan untuk menulis.'
  return
}

Write-Output ''
foreach ($path in $berkas.Keys) {
  [System.IO.File]::WriteAllLines($path, $berkas[$path], $enc)
}
Write-Output "Ditulis: $($berkas.Count) berkas."

# Pastikan berkas yang memakai token mengimpor theme.dart.
$polaImport = "import\s+'[^']*theme\.dart'"
$ditambah = 0
foreach ($path in $berkas.Keys) {
  $teks = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
  if ($teks -notmatch 'App(Radius|Spacing|Shadow)\.') { continue }
  if ($teks -match $polaImport) { continue }

  $lines = [System.IO.File]::ReadAllLines($path, [System.Text.Encoding]::UTF8)
  $sisip = -1
  for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^import ') { $sisip = $i }
    if ($lines[$i] -match '^import .*;(\s*//.*)?$' -and $lines[$i] -notmatch 'package:flutter/material') { continue }
    if ($lines[$i] -match "^import '.*';$") { $sisip = $i }
  }
  if ($sisip -lt 0) { continue }

  $baru = New-Object 'System.Collections.Generic.List[string]'
  $baru.AddRange([string[]]$lines[0..$sisip])
  $baru.Add("import 'package:quranku/app/theme.dart';")
  if ($sisip -lt $lines.Count - 1) {
    $baru.AddRange([string[]]$lines[($sisip + 1)..($lines.Count - 1)])
  }
  [System.IO.File]::WriteAllLines($path, $baru, $enc)
  Write-Output ("  import ditambahkan: " + $path.Replace("$root\", ''))
  $ditambah++
}
Write-Output "Import ditambahkan: $ditambah berkas."
