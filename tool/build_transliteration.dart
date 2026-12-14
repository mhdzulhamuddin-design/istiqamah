// Skrip sekali pakai: menyusun assets/data/quran_transliteration.json dari
// dataset transliterasi Latin (114 surah, 6236 ayat).
//
// Dijalankan lewat: dart run tool/build_transliteration.dart
// Sumber data: github.com/arynzo/quran-english-transliterations-json
//
// Serialisasi memakai jsonEncode (bukan string manual) supaya escaping
// kutip dan backslash dijamin benar.

import 'dart:convert';
import 'dart:io';

const String baseUrl =
    'https://raw.githubusercontent.com/arynzo/quran-english-transliterations-json/master/surahs';
const int jumlahSurah = 114;
const int totalAyatHarapan = 6236;

Future<void> main() async {
  final client = HttpClient();
  stdout.writeln('Mengambil $jumlahSurah surah...');

  // surah -> daftar ayat [{verse, text}]
  final data = <int, List<Map<String, Object>>>{};

  for (var n = 1; n <= jumlahSurah; n++) {
    final request = await client.getUrl(Uri.parse('$baseUrl/surah-$n.json'));
    final response = await request.close();
    if (response.statusCode != 200) {
      stderr.writeln('GAGAL surah $n: HTTP ${response.statusCode}');
      exitCode = 1;
      return;
    }
    final body = await response.transform(utf8.decoder).join();
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final verses = (decoded['verses'] as List<dynamic>).cast<Map<String, dynamic>>();

    final list = <Map<String, Object>>[];
    for (var i = 0; i < verses.length; i++) {
      final v = verses[i];
      final id = v['id'] as int;
      if (id != i + 1) {
        stderr.writeln('GAGAL surah $n: nomor ayat tidak urut di indeks $i');
        exitCode = 1;
        return;
      }
      final text = '${v['text'] ?? ''}'.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (text.isEmpty) {
        stderr.writeln('GAGAL surah $n ayat $id: teks kosong');
        exitCode = 1;
        return;
      }
      // Transliterasi harus Latin semua; huruf Arab berarti data salah sumber.
      if (RegExp(r'[\u0600-\u06FF]').hasMatch(text)) {
        stderr.writeln('GAGAL surah $n ayat $id: mengandung huruf Arab');
        exitCode = 1;
        return;
      }
      list.add({'chapter': n, 'verse': id, 'text': text});
    }
    data[n] = list;
    if (n % 20 == 0) stdout.writeln('  ...$n surah');
  }
  client.close();

  // Validasi jumlah ayat.
  final total = data.values.fold<int>(0, (a, b) => a + b.length);
  if (total != totalAyatHarapan) {
    stderr.writeln('GAGAL: total ayat $total, harus $totalAyatHarapan');
    exitCode = 1;
    return;
  }
  stdout.writeln('Total ayat: $total (sesuai)');

  // Susun objek dengan kunci string "1".."114" agar sama seperti
  // quran_arab.json.
  final out = <String, Object>{};
  for (var n = 1; n <= jumlahSurah; n++) {
    out['$n'] = data[n]!;
  }

  const encoder = JsonEncoder.withIndent('  ');
  final json = encoder.convert(out);

  // Validasi ulang: pastikan hasil serialisasi benar-benar bisa di-parse.
  final parsed = jsonDecode(json) as Map<String, dynamic>;
  var parsedTotal = 0;
  for (final v in parsed.values) {
    parsedTotal += (v as List<dynamic>).length;
  }
  if (parsedTotal != totalAyatHarapan) {
    stderr.writeln('GAGAL setelah serialisasi: $parsedTotal ayat');
    exitCode = 1;
    return;
  }

  final file = File('assets/data/quran_transliteration.json');
  file.writeAsStringSync(json);
  stdout.writeln('Tertulis: ${file.path}');
  stdout.writeln('Ukuran  : ${(file.lengthSync() / 1024).toStringAsFixed(1)} KB');
  stdout.writeln('Contoh  : 1:1 = ${(parsed['1'] as List)[0]['text']}');
}
