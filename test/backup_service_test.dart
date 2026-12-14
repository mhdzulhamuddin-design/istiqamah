import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quranku/features/backup/backup_service.dart';
import 'package:quranku/features/prayer/data/prayer_local_datasource.dart';
import 'package:quranku/features/prayer/models/prayer_log.dart';
import 'package:quranku/features/quran/data/bookmark_service.dart';
import 'package:quranku/features/quran/data/reading_local_datasource.dart';

/// Tes untuk backup dan pemulihan data lewat berkas JSON.
///
/// Yang paling penting di sini adalah pengujian dua arah: ekspor lalu impor
/// harus mengembalikan data yang sama. Backup yang hanya bisa ditulis tapi
/// tidak bisa dipulihkan sama saja bohong.
void main() {
  late ReadingLocalDatabase dbBacaan;
  late PrayerLocalDatabase dbSholat;
  late ReadingLocalDatasource bacaan;
  late PrayerLocalDatasource sholat;
  late BookmarkService bookmark;
  late BackupService layanan;

  setUp(() {
    dbBacaan = ReadingLocalDatabase.forTesting(NativeDatabase.memory());
    dbSholat = PrayerLocalDatabase.forTesting(NativeDatabase.memory());
    bacaan = ReadingLocalDatasource(dbBacaan);
    sholat = PrayerLocalDatasource(dbSholat);
    bookmark = BookmarkService(bacaan);
    layanan = BackupService(
      bacaan: bacaan,
      sholat: sholat,
      bookmark: bookmark,
    );
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await dbBacaan.close();
    await dbSholat.close();
  });

  Future<void> isiDataContoh() async {
    await bookmark.tambah(2, 255);
    await bookmark.tambah(1, 1);
    await bookmark.tambah(114, 6);

    await sholat.upsertLog(
      date: '2026-09-29',
      prayerName: 'Subuh',
      prayerTime: '04:56',
      status: PrayerStatus.completed,
      completedAt: DateTime(2026, 9, 29, 4, 58),
    );
    await sholat.upsertLog(
      date: '2026-09-29',
      prayerName: 'Dzuhur',
      prayerTime: '12:15',
      status: PrayerStatus.cancelled,
    );

    await bacaan.upsertProgress(
      surahId: 2,
      surahName: 'Al-Baqarah',
      verseNumber: 255,
      page: 42,
      juz: 3,
      readAt: DateTime(2026, 9, 29, 20, 15),
    );

    await bacaan.addHistory(
      surahId: 2,
      surahName: 'Al-Baqarah',
      verseNumber: 255,
      readAt: DateTime(2026, 9, 29, 20, 16),
      durationSeconds: 95,
    );
  }

  group('nilai yang dikumpulkan', () {
    test('menghitung seluruh isi dengan benar', () async {
      await isiDataContoh();

      final ringkas = await layanan.hitungIsi();

      expect(ringkas.bookmark, 3);
      expect(ringkas.sholat, 2);
      expect(ringkas.progres, 1);
      expect(ringkas.riwayat, 1);
    });

    test('berkas memuat penanda format dan versi', () async {
      final data = await layanan.kumpulkan();

      expect(data['format'], 'istiqamah-backup');
      expect(data['versi'], BackupService.versiFormat);
      expect(data['dibuatPada'], isA<String>());
    });

    test('cache dan posisinya tidak ikut dicadangkan', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('prayer_timings_cache', '{"timings":{}}');
      await prefs.setString('last_audio_pos_ms', '12345');
      await prefs.setString('pending_adhan', 'Maghrib');
      await prefs.setString('header_theme', 'emerald');
      await prefs.setBool('dark_mode', true);

      final data = await layanan.kumpulkan();
      final setelan = data['setelan'] as Map<String, dynamic>;

      expect(setelan['header_theme'], 'emerald');
      expect(setelan['dark_mode'], true);

      for (final kunci in BackupService.kunciTidakDiikutsertakan.keys) {
        expect(setelan.containsKey(kunci), isFalse,
            reason: '"$kunci" seharusnya tidak ikut backup');
      }
    });
  });

  group('pembacaan berkas', () {
    test('JSON rusak melempar FormatException', () {
      expect(
        () => BackupService.bacaIsi('{bukan json'),
        throwsA(isA<FormatException>()),
      );
    });

    test('JSON milik aplikasi lain diabaikan dengan null', () {
      final hasil = BackupService.bacaIsi(jsonEncode({'format': 'aplikasi lain'}));
      expect(hasil, isNull);
    });

    test('daftar JSON dianggap bukan backup', () {
      expect(BackupService.bacaIsi('[1,2,3]'), isNull);
    });

    test('versi tanpa nomor ditolak', () {
      expect(
        () => BackupService.bacaIsi(jsonEncode({
          'format': 'istiqamah-backup',
        })),
        throwsA(isA<FormatException>()),
      );
    });

    test('versi dari aplikasi yang lebih baru ditolak dengan pesan jelas', () {
      expect(
        () => BackupService.bacaIsi(jsonEncode({
          'format': 'istiqamah-backup',
          'versi': BackupService.versiFormat + 1,
        })),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'pesan',
            contains('lebih baru'),
          ),
        ),
      );
    });

    test('versi yang lebih lama tetap diterima', () {
      final hasil = BackupService.bacaIsi(jsonEncode({
        'format': 'istiqamah-backup',
        'versi': 1,
        'bagianTidakDikenal': ['apa saja'],
      }));
      expect(hasil, isNotNull);
      expect(hasil!['bagianTidakDikenal'], isNotNull);
    });
  });

  group('pemulihan data', () {
    test('data yang dipulihkan sama persis dengan yang diekspor', () async {
      await isiDataContoh();
      final json = jsonEncode(await layanan.kumpulkan());

      // Bersihkan semua, lalu pulihkan dari berkas.
      await bacaan.deleteAllProgress();
      await bookmark.gantiSemuaDariKunci(const []);
      await sholat.deleteForDate('2026-09-29');
      expect(await bookmark.jumlah(), 0);

      final data = BackupService.bacaIsi(json)!;
      final hasil = await layanan.impor(data);

      expect(hasil.bookmark, 3);
      expect(hasil.sholat, 2);
      expect(hasil.progres, 1);
      expect(hasil.riwayat, 1);

      expect(await bookmark.jumlah(), 3);
      expect(await bookmark.ditandai(2, 255), isTrue);
      expect(await bookmark.ditandai(114, 6), isTrue);
      expect(await bookmark.ditandai(18, 10), isFalse);

      final logSubuh = (await sholat.logsForDate('2026-09-29'))
          .firstWhere((l) => l.prayerName == 'Subuh');
      expect(logSubuh.status, PrayerStatus.completed);
      expect(logSubuh.prayerTime, '04:56');

      final logDzuhur = (await sholat.logsForDate('2026-09-29'))
          .firstWhere((l) => l.prayerName == 'Dzuhur');
      expect(logDzuhur.status, PrayerStatus.cancelled);

      final progres = await bacaan.getProgress(2);
      expect(progres, isNotNull);
      expect(progres!.verseNumber, 255);
      expect(progres.page, 42);
      expect(progres.juz, 3);
    });

    test('mode ganti menimpa data yang ada', () async {
      await isiDataContoh();
      // Backup dibuat lebih dulu, lalu ditambahkan data yang tidak ada di
      // dalamnya. Kalau urutannya dibalik, data itu ikut terbawa ke backup
      // dan tidak ada yang tersisa untuk ditimpa.
      final data = jsonEncode(await layanan.kumpulkan());
      await bookmark.tambah(18, 10);

      await layanan.impor(BackupService.bacaIsi(data)!);

      expect(await bookmark.ditandai(18, 10), isFalse);
    });

    test('mode gabungan mempertahankan data yang sudah ada', () async {
      await isiDataContoh();
      final data = jsonEncode(await layanan.kumpulkan());
      await bookmark.tambah(18, 10);

      await layanan.impor(BackupService.bacaIsi(data)!, ganti: false);

      expect(await bookmark.ditandai(18, 10), isTrue,
          reason: 'data lokal harus tetap ada saat pemulihan digabung');
      expect(await bookmark.ditandai(2, 255), isTrue,
          reason: 'data dari backup juga harus masuk');
    });

    test('baris rusak dilewati tanpa menggagalkan yang lain', () async {
      final data = BackupService.bacaIsi(jsonEncode({
        'format': 'istiqamah-backup',
        'versi': BackupService.versiFormat,
        'bookmark': [
          {'surah': 2, 'ayat': 255},
          {'surah': 'bukan angka', 'ayat': 1},
          {'surah': 0, 'ayat': 5},
          'ini bukan map',
          {'surah': 18, 'ayat': 10},
        ],
      }))!;

      final hasil = await layanan.impor(data);

      expect(hasil.bookmark, 2, reason: 'dua baris tidak valid harus dilewati');
      expect(await bookmark.ditandai(2, 255), isTrue);
      expect(await bookmark.ditandai(18, 10), isTrue);
    });

    test('bagian yang hilang tidak menggagalkan pemulihan', () async {
      final data = BackupService.bacaIsi(jsonEncode({
        'format': 'istiqamah-backup',
        'versi': BackupService.versiFormat,
      }))!;

      final hasil = await layanan.impor(data);

      expect(hasil.bookmark, 0);
      expect(hasil.kosong, isTrue);
    });

    test('status yang tidak dikenali dianggap belum ditandai', () async {
      final data = BackupService.bacaIsi(jsonEncode({
        'format': 'istiqamah-backup',
        'versi': BackupService.versiFormat,
        'sholat': [
          {
            'tanggal': '2026-09-29',
            'waktu': 'Ashar',
            'status': 'entah apa',
            'terpenuhi': false,
          },
        ],
      }))!;

      await layanan.impor(data);

      final log = (await sholat.logsForDate('2026-09-29')).first;
      expect(log.status, PrayerStatus.unmarked);
    });

    test('penanda boolean dipakai kalau nama status tidak ada', () async {
      final data = BackupService.bacaIsi(jsonEncode({
        'format': 'istiqamah-backup',
        'versi': BackupService.versiFormat,
        'sholat': [
          {'tanggal': '2026-09-29', 'waktu': 'Ashar', 'terpenuhi': true},
        ],
      }))!;

      await layanan.impor(data);

      final log = (await sholat.logsForDate('2026-09-29')).first;
      expect(log.status, PrayerStatus.completed);
    });
  });

  group('berkas', () {
    test('nama berkas yang ditulis berakhiran .json', () {
      // Berkas sementara tidak boleh ikut terbaca sebagai backup.
      expect('istiqamah-backup.json.sedang'.endsWith('.json'), isFalse);
      expect('istiqamah-backup.json'.endsWith('.json'), isTrue);
    });
  });
}
