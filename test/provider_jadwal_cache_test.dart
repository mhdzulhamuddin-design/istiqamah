import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quranku/features/prayer/providers/prayer_provider.dart';

/// Tes untuk pemuatan jadwal sholat dari cache lokal.
///
/// Latar belakang: [PrayerProvider.times] awalnya hanya diisi oleh halaman
/// Jadwal Sholat. Akibatnya beranda yang menampilkan "sholat berikutnya"
/// selalu kosong selama pengguna belum membuka halaman itu. Tes di bawah
/// menjaga agar jadwal tetap bisa dimuat dari cache tanpa jaringan.
void main() {
  // Bentuk cache sama seperti yang ditulis halaman Jadwal Sholat:
  // { "timings": { "Fajr": "04:56", ... }, "date": { ... } }
  String cache(Map<String, String> times) => json.encode({
        'timings': times,
        'date': {'readable': '30 September 2026'},
      });

  final jadwalLengkap = {
    'Fajr': '04:56',
    'Dhuhr': '12:15',
    'Asr': '15:27',
    'Maghrib': '18:18',
    'Isha': '19:27',
  };

  Future<void> denganCache(Object? nilai) async {
    SharedPreferences.setMockInitialValues(
      nilai == null ? {} : {'prayer_timings_cache': nilai},
    );
  }

  test('jadwal kosong pada cache menghasilkan null dan tidak melempar',
      () async {
    await denganCache(null);
    final provider = PrayerProvider();

    final hasil = await provider.loadTimesFromCache();

    expect(hasil, isFalse);
    expect(provider.times, isEmpty);
  });

  test('cache rusak tidak melempar, hanya dilaporkan gagal', () async {
    await denganCache('bukan json yang valid {{{');
    final provider = PrayerProvider();

    final hasil = await provider.loadTimesFromCache();

    expect(hasil, isFalse);
    expect(provider.times, isEmpty);
  });

  test('json yang bukan map dianggap gagal', () async {
    await denganCache('[1, 2, 3]');
    final provider = PrayerProvider();

    expect(await provider.loadTimesFromCache(), isFalse);
    expect(provider.times, isEmpty);
  });

  test('map tanpa blok timings dianggap gagal', () async {
    await denganCache(json.encode({'date': {'readable': 'x'}}));
    final provider = PrayerProvider();

    expect(await provider.loadTimesFromCache(), isFalse);
    expect(provider.times, isEmpty);
  });

  test('timings kosong dianggap gagal', () async {
    await denganCache(json.encode({'timings': <String, String>{}}));
    final provider = PrayerProvider();

    expect(await provider.loadTimesFromCache(), isFalse);
    expect(provider.times, isEmpty);
  });

  test('cache yang benar mengisi kelima waktu dengan nama aplikasi',
      () async {
    await denganCache(cache(jadwalLengkap));
    final provider = PrayerProvider();

    final hasil = await provider.loadTimesFromCache();

    expect(hasil, isTrue);
    // Kunci harus memakai nama versi aplikasi, bukan kunci API mentah,
    // karena inilah yang dibaca hitungSholatBerikutnya.
    expect(provider.times, {
      'Subuh': '04:56',
      'Dzuhur': '12:15',
      'Ashar': '15:27',
      'Maghrib': '18:18',
      'Isya': '19:27',
    });
  });

  test('waktu dengan sufiks timezone tetap diambil bagian jamnya', () async {
    // API Aladhan sering mengembalikan "04:56 (WIB)". Kalau sufiksnya ikut
    // terbawa, kartu sapaan akan menampilkan jam yang salah.
    await denganCache(
      json.encode({
        'timings': {
          'Fajr': '04:56 (WIB)',
          'Dhuhr': '12:15 (WIB)',
          'Asr': '15:27 (WIB)',
          'Maghrib': '18:18 (WIB)',
          'Isha': '19:27 (WIB)',
        },
      }),
    );
    final provider = PrayerProvider();

    expect(await provider.loadTimesFromCache(), isTrue);
    expect(provider.times['Subuh'], '04:56');
    expect(provider.times['Isya'], '19:27');
    for (final nilai in provider.times.values) {
      expect(nilai, matches(RegExp(r'^\d{2}:\d{2}$')));
    }
  });

  test('jadwal yang sudah ada tidak ditimpa oleh cache', () async {
    // Ini menjaga kasus ketika pengguna sudah membuka halaman Jadwal Sholat
    // dan mendapat jadwal segar dari server. Cache lokal bisa saja berasal
    // dari hari sebelumnya atau lokasi yang berbeda, jadi tidak boleh
    // menimpa data yang lebih baru.
    await denganCache(cache(jadwalLengkap));
    final provider = PrayerProvider();
    provider.setTimes({'Subuh': '05:10', 'Dzuhur': '12:20'});

    final hasil = await provider.loadTimesFromCache();

    expect(hasil, isTrue);
    expect(provider.times['Subuh'], '05:10');
    expect(provider.times['Dzuhur'], '12:20');
    expect(provider.times.length, 2, reason: 'cache tidak boleh menambah key');
  });
}
