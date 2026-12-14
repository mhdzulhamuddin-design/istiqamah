import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/normalisasi_terjemahan.dart';

void main() {
  group('membuang nomor catatan kaki', () {
    test('nomor menempel pada kata', () {
      expect(
        normalisasiTerjemahan(
          '(Yaitu) mereka yang beriman kepada yang gaib, melaksanakan salat, '
          'dan menginfakkan6) sebagian rezeki.',
        ),
        '(Yaitu) mereka yang beriman kepada yang gaib, melaksanakan salat, '
        'dan menginfakkan sebagian rezeki.',
      );
    });

    test('nomor setelah koma di dalam kurung', () {
      expect(
        normalisasiTerjemahan(
          '(Sesungguhnya orang-orang kafir,8) sama saja bagi mereka.',
        ),
        '(Sesungguhnya orang-orang kafir) sama saja bagi mereka.',
      );
    });

    test('titik di depan nomor dipertahankan karena tanda baca kalimat', () {
      // Titik di depan nomor adalah tanda baca kalimat, bukan pemisah catatan kaki.
      expect(
        normalisasiTerjemahan("pengikut-pengikut Fir'aun.2) Mereka memberitahu"),
        "pengikut-pengikut Fir'aun. Mereka memberitahu",
      );
    });

    test('nomor tiga angka', () {
      expect(
        normalisasiTerjemahan(
          'dalam keadaan berkelompok-kelompok,922) untuk diperlihatkan.',
        ),
        'dalam keadaan berkelompok-kelompok untuk diperlihatkan.',
      );
    });
  });

  group('kurung berpasangan tidak boleh rusak', () {
    test('kurung utuh tanpa catatan kaki tidak berubah', () {
      const asli = 'Dia (Muhammad) membaca (Alquran) yang diturunkan kepadanya.';
      expect(normalisasiTerjemahan(asli), asli);
    });

    test('kurung bersarang tetap utuh', () {
      const asli = 'a (b (c) d) e';
      expect(normalisasiTerjemahan(asli), asli);
    });

    test('ayat tanpa kurung tidak berubah', () {
      const asli = 'Segala yang ada di bumi akan musnah.';
      expect(normalisasiTerjemahan(asli), asli);
    });

    test('angka panjang di dalam kalimat tetap ada', () {
      const asli = 'Ayat ini berisi angka 1234567890 yang panjang.';
      expect(normalisasiTerjemahan(asli), asli);
    });

    test('huruf Arab tidak tersentuh', () {
      const arab = 'بسم الله الرحمن الرحيم';
      expect(normalisasiTerjemahan(arab), arab);
    });
  });

  group('kasus batas dan idempoten', () {
    test('dipanggil dua kali hasilnya sama', () {
      const asal = '(Yaitu) mereka beriman dan menginfakkan6) sebagian.';
      final sekali = normalisasiTerjemahan(asal);
      expect(normalisasiTerjemahan(sekali), sekali);
    });

    test('teks kosong aman', () {
      expect(normalisasiTerjemahan(''), '');
    });

    test('kurung tutup yatim dibuang dan tidak menyisakan spasi ganda', () {
      expect(
        normalisasiTerjemahan('selesai dengan tanda ) di sini'),
        'selesai dengan tanda di sini',
      );
    });

    test('batasan yang diketahui: angka diakhiri kurung selalu dianggap catatan kaki', () {
      // Di asset, catatan kaki menempel dengan beberapa gaya: 11), 21), 30).
      // Semuanya berakhir kurung, jadi pola tidak bisa membedakannya dari
      // angka biasa. Seluruh 689 kemunculan di asset sudah diperiksa manual
      // dan semuanya catatan kaki.
      expect(normalisasiTerjemahan('Ayat 2) lalu lanjut'), 'Ayat lalu lanjut');
    });
  });

  group('seluruh asset terjemahan', () {
    late Map<String, dynamic> asset;

    setUpAll(() {
      // Asset tidak bisa dibaca lewat rootBundle di flutter test, jadi dibaca
      // langsung dari berkas.
      final isi = File('assets/data/quran_indonesia.json').readAsStringSync();
      asset = json.decode(isi) as Map<String, dynamic>;
    });

    Iterable<Map<String, dynamic>> semuaAyat() sync* {
      for (final daftar in asset.values) {
        for (final ayat in daftar as List<dynamic>) {
          yield ayat as Map<String, dynamic>;
        }
      }
    }

    test('tidak ada nomor catatan kaki tersisa', () {
      final tersisa = <String>[];
      for (final ayat in semuaAyat()) {
        final teks = normalisasiTerjemahan(ayat['text'] as String? ?? '');
        if (RegExp(r'\d{1,4}\)').hasMatch(teks)) {
          tersisa.add("${ayat['chapter']}:${ayat['verse']}");
        }
      }
      expect(tersisa, isEmpty, reason: 'masih tersisa: ${tersisa.take(10).join(', ')}');
    });

    test('semua kurung ayat jadi berpasangan', () {
      final tidakSeimbang = <String>[];
      for (final ayat in semuaAyat()) {
        final teks = normalisasiTerjemahan(ayat['text'] as String? ?? '');
        final buka = RegExp(r'\(').allMatches(teks).length;
        final tutup = RegExp(r'\)').allMatches(teks).length;
        if (buka != tutup) {
          tidakSeimbang.add("${ayat['chapter']}:${ayat['verse']} $buka/$tutup");
        }
      }
      expect(
        tidakSeimbang,
        isEmpty,
        reason: 'kurung tidak berpasangan: ${tidakSeimbang.take(10).join(', ')}',
      );
    });

    test('tidak ada ayat yang teksnya jadi kosong', () {
      for (final ayat in semuaAyat()) {
        expect(
          normalisasiTerjemahan(ayat['text'] as String? ?? ''),
          isNotEmpty,
          reason: "ayat ${ayat['chapter']}:${ayat['verse']} jadi kosong",
        );
      }
    });
  });
}
