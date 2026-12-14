param(
  [Parameter(Mandatory = $true)][string[]]$File,
  [string]$KosakataDari = ''
)

# Validator teks untuk mendeteksi kerusakan yang sering muncul saat menulis
# berkas panjang secara bertahap.
#
# CATATAN PENTING SOAL RIWAYAT KEGAGALAN
#
# Percobaan pertama memakai regex untuk mendeteksi "dua kata menempel", misalnya
# menjadwalkantepat dan notifikasiadzan. Cara itu GAGAL dan tidak boleh
# dipakai lagi: pola hurufnya sama persis dengan kata yang benar
# ("dijadwalkan tepat"), sehingga hampir setiap baris bahasa Indonesia biasa
# dilaporkan salah. Aturan itu menghasilkan 12 laporan palsu dari 7 baris
# sementara tetap missesweet trash yang paling penting.
#
# Pendekatan yang benar untuk kata menempel: bandingkan dengan KOSAKATA.
# Semua kata yang sudah muncul dengan spasi yang benar di proyek ini
# dianggap sah. sebuah token yang tidak ada di kosakata, tetapi bisa dipecah
# menjadi dua kata yang ADA di kosakata, dicurigai_words yang_spasi_hilang.
#
# Yang bisa diperiksa mesin ada di bawah. Yang tidak bisa: kalimat yang salah
# makna tetapi tersusun dari huruf Latin yang sah. Itu tetap harus dibaca
# manusia, dan itulah sebabnya halaman berisi teks Arab atau paragraf panjang
# selalu ditampilkan sebagai pratinjau gambar sebelum dianggap selesai.
#
# Regex di file ini sengaja hanya memakai karakter ASCII. Versi sebelumnya
# memakai rentang huruf Arab langsung dan PowerShell membacanya sebagai ANSI,
# sehingga regex-nya hancur.

$ErrorCount = 0

# --- kosakata dari corpus proyek ---------------------------------------------
# Kata dianggap sah bila muncul sebagai token terpisah (dipisah spasi atau
# tanda baca) di berkas sumber proyek. Nama berkas, package, dan URL ikut
# dimasukkan karena memang sah muncul tanpa spasi.
$kataSah = New-Object 'System.Collections.Generic.HashSet[string]'
if ($KosakataDari) {
  $sumber = Get-ChildItem $KosakataDari -Recurse -Include *.dart,*.md,*.yaml -ErrorAction SilentlyContinue
  foreach ($s in $sumber) {
    $teks = Get-Content $s.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $teks) { continue }
    foreach ($t in [regex]::Matches($teks.ToLowerInvariant(), '[a-z][a-z0-9_]{2,}')) {
      [void]$kataSah.Add($t.Value)
    }
  }
  # Kata fungsi dan bentukWg unification yang sering muncul sebagai hasil
  # penggabungan. Kalau tidak dimasukkan, setiap "dan", "yang", "tidak" akan
  # dianggap tidak ada di kosakata dan setiap baris dilaporkan.
  foreach ($w in @('dan','yang','untuk','tidak','agar','saat','pada','dari','akan','ini','adalah','tetap','masih','hanya','bukan','tetapi','kepada','adzan','waktu','tepat','dijadwalkan','terjadwal','selalu','pernah','di','ke','itu','atau','juga','saja','sudah','belum','dalam','oleh','sebagai','dengan','awal','nanti','sebenarnya','melalui','ketika','benar','ingat','hasil','waktu','the','and','of','to','in')) {
    [void]$kataSah.Add($w)
  }
}

function Test-KataMenempel($token, $kosakata) {
  # Token tidak ada di kosakata sendiri?
  if ($kosakata.Contains($token)) { return $null }

  # Suffix klitik bahasa Indonesia sering membuat kata sah terlihat seperti
  # dua kata yang menempel: mengisi -> mengisi + nya, fiturnya -> fitur + nya.
  # Semuanya sah, jadi buang dulu sebelum dipecah. Kalau sisa stem-nya ada di
  # kosakata, kata itu benar dan tidak dilaporkan.
  foreach ($klitik in @('nya', 'mu', 'ku', 'lah', 'pun', 'kah')) {
    if ($token.Length -gt ($klitik.Length + 3) -and $token.EndsWith($klitik)) {
      $stem = $token.Substring(0, $token.Length - $klitik.Length)
      if ($kosakata.Contains($stem)) { return $null }
    }
  }

  # Coba dipecah di setiap posisi. Kalau ada satu pecahan yang keduanya ada di
  # kosakata, kemungkinan besar spasi hilang di titik itu.
  for ($i = 3; $i -lt $token.Length - 2; $i++) {
    $a = $token.Substring(0, $i)
    $b = $token.Substring($i)
    if ($kosakata.Contains($a) -and $kosakata.Contains($b)) { return $a + '|' + $b }
  }
  return $null
}

# Identifier buram, misalnya ID video YouTube "ixSGap9FTKY". Kode memang
# campuran huruf besar-kecil dan angka, jadi pola huruf kapital di tengah kata
# tidak berlaku untuknya. Ciri: panjang >= 8, ada angka, ada huruf kapital,
# dan tidak ada tanda baca.
function Test-IdBuram($token) {
  if ($token.Length -lt 8) { return $false }
  if ($token -notmatch '[0-9]') { return $false }
  if ($token -notmatch '[A-Z]') { return $false }
  if ($token -match '[^A-Za-z0-9_-]') { return $false }
  return $true
}

# Transliterasi doa memakai huruf kapital di tengah kata sebagai penanda bunyi
# ll dan hamzah: "rasuluLLaah", "SubhaanaLLaahi", "abduLLaahi", "Allaah".
# Itu konvensi yang disengaja, jadi aturan "kapital di tengah kata" tidak
# berlaku untuknya.
#
# Tanpa pengecualian ini, alat menandai kata-kata itu setiap kali dijalankan
# dan laporannya jadi tidak dipercaya. Alat yang terlalu sering berbohong
# lebih buruk daripada tidak ada alat sama sekali.
function Test-TransliterasiDoa($token) {
  if ($token -match 'LLa') { return $true }
  if ($token -match 'lla') { return $true }
  return $false
}

# Ambil token utuh yang memuat potongan yang cocok. Regex seperti
# '[a-z]{2,}[A-Z]{2,}[a-z]' bisa menyanga bagian tengah ID buram: dari
# "ixSGap9FTKY" ia mencocokkan "ixSGa", yang panjangnya cuma lima sehingga
# Test-IdBuram akan bilang bukan ID. Yang perlu diperiksa justru token
# utuhnya.
function Get-TokenLengkap($line, $idx, $panjang) {
  $awal = $idx
  while ($awal -gt 0 -and $line[$awal - 1] -match '[A-Za-z0-9_-]') { $awal-- }
  $akhir = $idx + $panjang
  while ($akhir -lt $line.Length -and $line[$akhir] -match '[A-Za-z0-9_-]') { $akhir++ }
  return $line.Substring($awal, $akhir - $awal)
}

# Ambil hanya bagian yang layak diperiksa dari sebuah baris Dart: isi komentar
# dan isi string. Kode itu bukan prosa, jadi pemeriksaan karakter asing dan
# kata menempel tidak berlaku untuknya.
#
# Percobaan tanpa fungsi ini melaporkan 594 baris, hampir semuanya false
# positive dari kode: VoidCallback terpecah jadi all + back, dhikr['arabic']
# dianggap tanda baca di dalam kata, dan ID YouTube ixSGap9FTKY dianggap
# huruf kapital acak. Tidak ada satu pun dari itu kerusakan.
#
# Yang ISIBARU layak diperiksa adalah isi string, karena itulah teks yang
# benar-benar tampil di layar pengguna.
function Get-TeksDart([string]$line) {
  $hasil = New-Object System.Text.StringBuilder
  $dalamString = $false
  $penutup = ''
  $dalamKomentar = $false
  $dalamInterpolasi = $false
  $kutip = 0

  for ($i = 0; $i -lt $line.Length; $i++) {
    $c = $line[$i]

    if ($dalamKomentar) {
      [void]$hasil.Append($c)
      continue
    }

    if ($dalamInterpolasi) {
      # Kode di dalam ${ } bukan prosa. Buang saja sampai baris habis.
      continue
    }

    if ($dalamString) {
      [void]$hasil.Append($c)
      if ($c -eq $penutup) {
        # String dengan interpolasi ${...} boleh memuat kutip di dalamnya, dan
        # kutip itu bukan penutup._done juga, mis. ${dhikr['arabic']}.
        $sisa = $line.Substring($i)
        if ($sisa -match '\$\{') {
          # Masih di dalam interpolasi. Lanjut sampai baris habis.
          $dalamString = $false
          $dalamInterpolasi = $true
        } elseif ($penutup -ne '`' -or ($i + 1) -lt $line.Length) {
          $dalamString = $false
        }
      }
      continue
    }

    # Mulai komentar bila // di luar string.
    if ($c -eq '/' -and ($i + 1) -lt $line.Length -and $line[$i + 1] -eq '/') {
      $dalamKomentar = $true
      [void]$hasil.Append('  ')
      $i++
      continue
    }

    # Mulai string bila ' atau " di luar komentar.
    if ($c -eq "'" -or $c -eq '"' -or $c -eq '`') {
      $dalamString = $true
      $penutup = $c
      [void]$hasil.Append(' ')
      $kutip++
      continue
    }

    # Sisanya adalah kode. Buang supaya tidak diperiksa.
    if ($c -eq ' ') { [void]$hasil.Append(' ') }
  }

  return $hasil.ToString()
}

foreach ($f in $File) {
  if (-not (Test-Path $f)) {
    Write-Output "SKIP  $f (tidak ada)"
    continue
  }
  $lines = Get-Content $f -Encoding UTF8
  $adalahDart = $f.EndsWith('.dart')
  Write-Output "=== $f ($($lines.Count) baris) ==="

  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    if ($adalahDart) {
      $line = Get-TeksDart $line
      if (-not $line.Trim()) { continue }
    }
    $n = $i + 1
    $laporan = New-Object System.Collections.ArrayList

    # --- 1. Karakter dari blok yang tidak mungkin muncul -------------------
    # CJK, Hiragana, Katakana, Hangul, Cyrillic, Tifinagh. Blok Arab SENGAJA
    # tidak ikut: halaman panduan sholat memang memuat teks Arab.
    $bad = [regex]::Matches($line, '[\u2E80-\u2FFF\u3000-\u30FF\u3400-\u4DBF\u4E00-\u9FFF\uAC00-\uD7AF\u0400-\u04FF\u2D30-\u2D7F]')
    if ($bad.Count -gt 0) {
      $kode = ($bad | ForEach-Object { 'U+{0:X4}' -f [int][char]$_.Value }) -join ','
      [void]$laporan.Add(("karakter asing [$kode]"))
    }

    # --- 2. Huruf kapital terselip di tengah kata ------------------------
    # Dua bentuk yang pernah muncul:
    #   serverETCional  -> huruf kapital_RUN di tengah kata
    #   MenDAQi         -> awal kapital lalu kapital di tengah
    # Huruf kapital di awal kata saja (Istiqamah, Prayer) bukan corruption.
    # Token yang berupa identifier buram, seperti ID video YouTube, sengaja
    # dilewati: kodenya memang campuran huruf besar-kecil dan angka, dan itu
    # bukan tanda kerusakan.
    foreach ($m in [regex]::Matches($line, '[a-z]{2,}[A-Z]{2,}[a-z]')) {
      $token = Get-TokenLengkap $line $m.Index $m.Length
      if ((-not (Test-IdBuram $token)) -and (-not (Test-TransliterasiDoa $token))) {
        [void]$laporan.Add("kapital di tengah kata: '$($m.Value)'")
      }
    }
    foreach ($m in [regex]::Matches($line, '\b[A-Z][a-z]{2,}[A-Z]{2,}[a-z]')) {
      $token = Get-TokenLengkap $line $m.Index $m.Length
      if ((-not (Test-IdBuram $token)) -and (-not (Test-TransliterasiDoa $token))) {
        [void]$laporan.Add("kapital di tengah kata: '$($m.Value)'")
      }
    }
    # Bentuk huruf kapital berturut-turut tanpa huruf kecil di antaranya, mis.
    # "BEC" atau "SYS" yang terselip di tengah kalimat Indonesia.
    foreach ($m in [regex]::Matches($line, '[a-z]{3,}[A-Z]{3,}')) {
      if (-not (Test-IdBuram (Get-TokenLengkap $line $m.Index $m.Length))) {
        [void]$laporan.Add("huruf kapital acak: '$($m.Value)'")
      }
    }

    # --- 3. Kurung siku yang terselip di dalam kata ----------------------
    # Yang benar-benar rusak adalah "bukan]naskah", yaitu ']' yang langsung
    # diikuti huruf.
    #
    # Pola [a-z][ PADA TIDAK DIPAKAI. Dalam kode Dart, dhikr['arabic'] dan
    # Widget yang dirujuk [Bar] di doc comment sangat sering muncul dan
    # semuanya benar. Untuk ["Symbol"] yang benar, tanda kurung siku selalu
    # diikuti spasi, tanda baca, atau akhir baris, bukan huruf.
    foreach ($m in [regex]::Matches($line, '\][a-z]')) {
      [void]$laporan.Add("kurung siku di dalam kata: '$($m.Value)'")
    }

    # --- 3b. Artefak pipa di dalam kata ----------------------------------
    # Kerusakan nyata yang pernah ditemukan: "riwayat\_today" berisi U+005C
    # lalu U+007C yang sisip di tengah kata, sebelum huruf.
    #
    # Dua aturan sebelumnya gagal di sini dan tidak boleh dipakai lagi:
    #   - ikut memeriksa backslash: \n dan \s di kode Dart adalah escape
    #     sequence yang sah, hasilnya lebih dari seratus laporan palsu.
    #   - pola 'huruf + pipa': cara itu tidak akan menangkap "\|", karena
    #     backslash ada di antara huruf dan pipanya.
    #
    # Karena itu backslash dibuat OPSIONAL di sini.
    #
    # Pengecualian: payload notifikasi sengaja memakai pipa sebagai pemisah,
    # misalnya 'adhan|$prayerName'. Setelah pipa ada $, yang berarti pipa
    # memang disengaja, jadi dilewati.
    foreach ($m in [regex]::Matches($line, '[a-z0-9]\\?\|(?!\$)')) {
      [void]$laporan.Add("pipa di dalam kata: '$($m.Value)'")
    }

    # --- 4. Kata yang spasinya hilang -------------------------------------
    # Hanya token di dalam komentar dan teks biasa. Token di dalam string URL,
    # nama class, dan nama berkas dilewati karena memang tidak ber-spasi.
    if ($kataSah.Count -gt 0 -and $line -notmatch 'https?://') {
      # Buang URL, path, dan identifier titik sebelum diperiksa.
      $siap = [regex]::Replace($line, '[\w/]+\.[a-z]{2,4}(:\d+)?', ' ')
      $siap = [regex]::Replace($siap, '`[^`]*`', ' ')
      foreach ($m in [regex]::Matches($siap, '[A-Za-z][a-z]{5,}')) {
        # Diawali huruf kapital pun harus ikut. Versi pertama memakai
        # [a-z]{6,} sehingga kata seperti 'Awalnya' terambil tanpa huruf A-nya,
        # jadi 'walnya', lalu pecah jadi wal + nya dan dilaporkan palsu.
        $pecah = Test-KataMenempel $m.Value.ToLowerInvariant() $kataSah
        if ($pecah) {
          [void]$laporan.Add("kemungkinan spasi hilang: '$($m.Value)' -> $($pecah -replace '\|', ' + ')")
        }
      }
    }

    if ($laporan.Count -gt 0) {
      $ErrorCount++
      $unik = ($laporan | Select-Object -Unique) -join '; '
      Write-Output ("  [{0}] {1}" -f $n, $unik)
      Write-Output ("       {0}" -f $line.Trim())
    }
  }
}

Write-Output ""
if ($ErrorCount -eq 0) {
  Write-Output "BERSIH: tidak ada pola kerusakan yang terdeteksi."
} else {
  Write-Output "PERLU DIPERBAIKI: $ErrorCount baris."
}
Write-Output "Catatan: aturan kata-menempel memakai kosakata proyek, jadi kata"
Write-Output "yang benar tetapi belum pernah muncul di proyek akan dilaporkan."
Write-Output "Tinjau satu per satu. Kalimat yang salah makna tetap tidak tertangkap."
Write-Output ""
Write-Output "PENCUALIAN YANG SUDAH DIKETAHUI. Laporan berikut SALAH dan boleh"
Write-Output "diabaikan. Jangan 'memperbaiki' yang tidak rusak:"
Write-Output ""
Write-Output "  rasuluLLaah, SubhaanaLLaahi, abduLLaahi, Allaah"
Write-Output "    Transliterasi doa memakai huruf kapital di tengah kata sebagai"
Write-Output "    penanda bunyi ll dan hamzah. Itu konvensi yang disengaja."
Write-Output ""
Write-Output "  Fallback, spite, VoidCallback, dhikr['arabic']"
Write-Output "    Istilah teknis, bukan bahasa Indonesia."
Write-Output ""
Write-Output "  Salatiga, Tanimbar, Taliabu, Arabnya, Padahal, Sentry"
Write-Output "    Nama tempat, kata turunan, dan nama merek."
Write-Output ""
Write-Output "  tersisa, tercatat, tersentuh, tergambar, terdekat,"
Write-Output "  terpenting, terkontrol, materialicons, jamnya, Alkitab"
Write-Output "    Awalan ter- dan akhiran -nya adalah morphology bahasa Indonesia"
Write-Output "    yang sah. Aturan kata-menempel memecahnya jadi dua kata yang kebetulan"
Write-Output "    ada di kosakata, jadi dilaporkan salah."
Write-Output "    Nama tempat dan kata turunan. Kosakata proyek belum memuatnya."
