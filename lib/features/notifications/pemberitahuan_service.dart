import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../prayer/models/prayer_log.dart';

/// Jenis pemberitahuan yang ditampilkan di pusat pemberitahuan.
enum JenisPemberitahuan {
  /// Waktu shalat telah masuk.
  waktuSholat,

  /// Pengingat sebelum / sesudah waktu shalat.
  pengingat,

  /// Informasi umum dari aplikasi.
  info,
}

/// Satu entri di pusat pemberitahuan.
///
/// Disimpan lokal bersama status sudah/belum dibaca, sehingga lencana di
/// beranda tetap akurat walau aplikasi ditutup. Tidak ada data yang dikirim
/// ke server: aplikasi ini offline-first.
class Pemberitahuan {
  const Pemberitahuan({
    required this.id,
    required this.judul,
    required this.isi,
    required this.waktu,
    required this.jenis,
    this.rute,
    this.dibaca = false,
  });

  /// ID unik dan deterministik (mis. `sholat-20261030-Subuh`).
  ///
  /// Karena deterministik, sinkronisasi berulang tidak akan membuat entri
  /// ganda untuk kejadian yang sama.
  final String id;

  final String judul;
  final String isi;

  /// Waktu kejadian, bukan waktu entri dibuat. Ini yang dipakai untuk
  /// mengelompokkan pemberitahuan per hari.
  final DateTime waktu;

  final JenisPemberitahuan jenis;

  /// Rute yang dibuka saat entri diketuk, bila ada.
  final String? rute;

  final bool dibaca;

  Pemberitahuan copyWith({bool? dibaca}) => Pemberitahuan(
        id: id,
        judul: judul,
        isi: isi,
        waktu: waktu,
        jenis: jenis,
        rute: rute,
        dibaca: dibaca ?? this.dibaca,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'isi': isi,
        'waktu': waktu.toIso8601String(),
        'jenis': jenis.name,
        'rute': rute,
        'dibaca': dibaca,
      };

  /// Membaca satu entri dari penyimpanan. Mengembalikan `null` bila datanya
  /// rusak, agar satu baris bermasalah tidak membuat seluruh kotak masuk
  /// gagal dimuat.
  static Pemberitahuan? dariJson(Object? nilai) {
    if (nilai is! Map) return null;
    final id = nilai['id'];
    final judul = nilai['judul'];
    final isi = nilai['isi'];
    final waktu = DateTime.tryParse('${nilai['waktu'] ?? ''}');
    if (id is! String || id.isEmpty) return null;
    if (judul is! String || isi is! String || waktu == null) return null;

    final jenisNama = '${nilai['jenis'] ?? ''}';
    final jenis = JenisPemberitahuan.values.firstWhere(
      (j) => j.name == jenisNama,
      orElse: () => JenisPemberitahuan.info,
    );
    final rute = nilai['rute'];

    return Pemberitahuan(
      id: id,
      judul: judul,
      isi: isi,
      waktu: waktu,
      jenis: jenis,
      rute: rute is String && rute.isNotEmpty ? rute : null,
      dibaca: nilai['dibaca'] == true,
    );
  }
}

/// Pusat pemberitahuan lokal.
///
/// Sumbernya adalah jadwal sholat yang tersimpan di perangkat dan preferensi
/// pengingat. Setiap kali jadwal dimuat (beranda, halaman jadwal, atau saat
/// aplikasi kembali ke depan), [sinkronkanJadwalSholat] menambahkan entri
/// untuk kejadian yang sudah lewat hari ini. Hasilnya: lonceng di beranda
/// punya isi nyata tanpa memerlukan server maupun koneksi internet.
class PemberitahuanService {
  PemberitahuanService._();

  static final PemberitahuanService instance = PemberitahuanService._();

  /// Kunci SharedPreferences tempat kotak masuk disimpan.
  static const String kunciPenyimpanan = 'pemberitahuan_inbox_v1';

  /// Batas jumlah entri agar penyimpanan tidak tumbuh tanpa henti.
  static const int _batasItem = 120;

  /// Entri yang lebih tua dari ini dibuang saat penyimpanan dirapikan.
  static const Duration _batasUsia = Duration(days: 30);

  /// Daftar pemberitahuan, terbaru lebih dulu.
  final ValueNotifier<List<Pemberitahuan>> daftar =
      ValueNotifier<List<Pemberitahuan>>(const <Pemberitahuan>[]);

  /// Jumlah pemberitahuan yang belum dibaca (dipakai untuk lencana lonceng).
  final ValueNotifier<int> belumDibaca = ValueNotifier<int>(0);

  Future<void> _antrean = Future<void>.value();
  bool _sudahDimuat = false;

  /// Jalankan perubahan secara berurutan.
  ///
  /// Beberapa pemanggil (beranda, halaman jadwal, halaman pemberitahuan) bisa
  /// memicu sinkronisasi hampir bersamaan. Tanpa antrean, dua operasi
  /// baca-ubah-tulis bisa saling menimpa dan entri baru hilang.
  Future<T> _denganKunci<T>(Future<T> Function() aksi) {
    final hasil = _antrean.then((_) => aksi());
    _antrean = hasil.then<void>((_) {}, onError: (_) {});
    return hasil;
  }

  /// Muat kotak masuk dari penyimpanan. Aman dipanggil berkali-kali.
  Future<void> muat({bool paksa = false}) async {
    if (_sudahDimuat && !paksa) return;
    await _denganKunci(_muatDariDisk);
  }

  Future<void> _muatDariDisk() async {
    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getString(kunciPenyimpanan);
    final hasil = <Pemberitahuan>[];

    if (mentah != null && mentah.isNotEmpty) {
      try {
        final terurai = jsonDecode(mentah);
        if (terurai is List) {
          for (final item in terurai) {
            final p = Pemberitahuan.dariJson(item);
            if (p != null) hasil.add(p);
          }
        }
      } catch (e) {
        debugPrint('Pemberitahuan: gagal membaca penyimpanan: $e');
      }
    }

    _terapkan(hasil);
    _sudahDimuat = true;
  }

  /// Tambahkan banyak entri sekaligus. Entri dengan ID yang sudah ada
  /// dilewati, jadi pemanggilan berulang tetap aman.
  Future<void> tambahBanyak(Iterable<Pemberitahuan> baru) async {
    if (baru.isEmpty) return;
    await _denganKunci(() async {
      if (!_sudahDimuat) await _muatDariDisk();

      final peta = <String, Pemberitahuan>{
        for (final p in daftar.value) p.id: p,
      };
      var berubah = false;
      for (final p in baru) {
        if (peta.containsKey(p.id)) continue;
        peta[p.id] = p;
        berubah = true;
      }
      if (!berubah) return;

      final hasil = _rapikan(peta.values);
      _terapkan(hasil);
      await _simpanKeDisk(daftar.value);
    });
  }

  /// Tandai satu entri sudah dibaca.
  Future<void> tandaiDibaca(String id) async {
    await _denganKunci(() async {
      if (!_sudahDimuat) await _muatDariDisk();

      var berubah = false;
      final hasil = <Pemberitahuan>[];
      for (final p in daftar.value) {
        if (p.id == id && !p.dibaca) {
          hasil.add(p.copyWith(dibaca: true));
          berubah = true;
        } else {
          hasil.add(p);
        }
      }
      if (!berubah) return;

      _terapkan(hasil);
      await _simpanKeDisk(daftar.value);
    });
  }

  /// Hapus satu entri.
  ///
  /// Daftar di memori diperbarui lebih dulu (sinkron), baru ditulis ke disk.
  /// Urutan ini penting untuk `Dismissible`: widget yang sedang digeser harus
  /// langsung hilang dari daftar agar tidak memicu error "dismissed widget is
  /// still part of the tree".
  Future<void> hapus(String id) async {
    _terapkan(daftar.value.where((p) => p.id != id));
    await _denganKunci(() async {
      if (!_sudahDimuat) await _muatDariDisk();
      final hasil = daftar.value.where((p) => p.id != id).toList();
      _terapkan(hasil);
      await _simpanKeDisk(daftar.value);
    });
  }

  /// Tandai semua entri sudah dibaca.
  Future<void> tandaiSemuaDibaca() async {
    await _denganKunci(() async {
      if (!_sudahDimuat) await _muatDariDisk();
      if (belumDibaca.value == 0) return;

      final hasil = [
        for (final p in daftar.value) p.dibaca ? p : p.copyWith(dibaca: true),
      ];
      _terapkan(hasil);
      await _simpanKeDisk(daftar.value);
    });
  }

  /// Kosongkan seluruh kotak masuk.
  Future<void> hapusSemua() async {
    await _denganKunci(() async {
      if (!_sudahDimuat) await _muatDariDisk();
      _terapkan(const <Pemberitahuan>[]);
      await _simpanKeDisk(const <Pemberitahuan>[]);
    });
  }

  /// Buat entri pemberitahuan dari jadwal sholat hari ini.
  ///
  /// Hanya kejadian yang sudah lewat yang dicatat, sehingga kotak masuk
  /// tidak pernah "membocorkan" jadwal yang belum terjadi. Pengingat
  /// sebelum/sesudah hanya dibuat bila pengguna mengaktifkannya.
  Future<void> sinkronkanJadwalSholat(Map<String, String> times) async {
    if (times.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final pengingatAktif = prefs.getBool('prayer_notifications') ?? false;
    final sebelumAktif = prefs.getBool('remind_before') ?? true;
    final sesudahAktif = prefs.getBool('remind_after') ?? false;
    final sebelumMenit = prefs.getInt('remind_before_minutes') ?? 1;
    final sesudahMenit = prefs.getInt('remind_after_minutes') ?? 30;

    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final stempel = _stempelTanggal(hariIni);
    final baru = <Pemberitahuan>[];

    for (final nama in PrayerNames.all) {
      final waktu = _parseJam(hariIni, times[nama]);
      if (waktu == null) continue;

      // Masuknya waktu shalat selalu dicatat, walaupun pengingat otomatis
      // dimatikan. Pengguna tetap bisa melihat riwayat waktunya hari ini.
      if (!waktu.isAfter(sekarang)) {
        baru.add(Pemberitahuan(
          id: 'sholat-$stempel-$nama',
          judul: 'Waktu sholat $nama',
          isi: 'Telah masuk waktu sholat $nama pukul ${_formatJam(waktu)}.',
          waktu: waktu,
          jenis: JenisPemberitahuan.waktuSholat,
          rute: '/prayer-times',
        ));
      }

      if (!pengingatAktif) continue;
      if (!(prefs.getBool('remind_prayer_$nama') ?? true)) continue;

      if (sebelumAktif && sebelumMenit > 0) {
        final t = waktu.subtract(Duration(minutes: sebelumMenit));
        if (!t.isAfter(sekarang)) {
          baru.add(Pemberitahuan(
            id: 'pengingat-sebelum-$stempel-$nama',
            judul: 'Pengingat sholat $nama',
            isi: '$sebelumMenit menit lagi waktu shalat $nama '
                '(${_formatJam(waktu)}).',
            waktu: t,
            jenis: JenisPemberitahuan.pengingat,
            rute: '/prayer-times',
          ));
        }
      }

      if (sesudahAktif) {
        final t = waktu.add(Duration(minutes: sesudahMenit));
        if (!t.isAfter(sekarang)) {
          baru.add(Pemberitahuan(
            id: 'pengingat-sesudah-$stempel-$nama',
            judul: 'Sudahkah sholat $nama?',
            isi: 'Waktu $nama sudah lewat $sesudahMenit menit. '
                'Tandai bila sudah ditunaikan.',
            waktu: t,
            jenis: JenisPemberitahuan.pengingat,
            rute: '/prayer-times',
          ));
        }
      }
    }

    await _denganKunci(() async {
      if (!_sudahDimuat) await _muatDariDisk();

      final peta = <String, Pemberitahuan>{
        for (final p in daftar.value) p.id: p,
      };
      var berubah = false;

      // Entri hari-hari sebelumnya tidak perlu terus menghitung lencana.
      // Riwayatnya tetap tersimpan, hanya ditandai sudah dibaca.
      for (final entry in peta.entries.toList()) {
        final p = entry.value;
        if (!p.dibaca && _tanggal(p.waktu).isBefore(hariIni)) {
          peta[entry.key] = p.copyWith(dibaca: true);
          berubah = true;
        }
      }

      for (final p in baru) {
        if (peta.containsKey(p.id)) continue;
        peta[p.id] = p;
        berubah = true;
      }
      if (!berubah) return;

      final hasil = _rapikan(peta.values);
      _terapkan(hasil);
      await _simpanKeDisk(daftar.value);
    });
  }

  /// Urutkan (terbaru dulu), buang entri kedaluwarsa, dan batasi jumlahnya.
  List<Pemberitahuan> _rapikan(Iterable<Pemberitahuan> item) {
    final batas = DateTime.now().subtract(_batasUsia);
    final hasil = item.where((p) => p.waktu.isAfter(batas)).toList()
      ..sort((a, b) => b.waktu.compareTo(a.waktu));
    if (hasil.length > _batasItem) {
      hasil.removeRange(_batasItem, hasil.length);
    }
    return hasil;
  }

  void _terapkan(Iterable<Pemberitahuan> item) {
    final hasil = _rapikan(item);
    daftar.value = List<Pemberitahuan>.unmodifiable(hasil);
    belumDibaca.value = hasil.where((p) => !p.dibaca).length;
  }

  Future<void> _simpanKeDisk(List<Pemberitahuan> item) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      kunciPenyimpanan,
      jsonEncode([for (final p in item) p.toJson()]),
    );
  }

  static DateTime? _parseJam(DateTime hari, String? teks) {
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(teks ?? '');
    if (m == null) return null;
    final jam = int.tryParse(m.group(1)!);
    final menit = int.tryParse(m.group(2)!);
    // Jadwal di cache bisa rusak. Regex menerima "99:99" dan DateTime akan
    // melempar RangeError, menggagalkan seluruh muat daftar pemberitahuan.
    if (jam == null || menit == null || jam > 23 || menit > 59) return null;
    return DateTime(hari.year, hari.month, hari.day, jam, menit);
  }

  static String _formatJam(DateTime waktu) =>
      '${waktu.hour.toString().padLeft(2, '0')}:'
      '${waktu.minute.toString().padLeft(2, '0')}';

  static String _stempelTanggal(DateTime tanggal) => '${tanggal.year}'
      '${tanggal.month.toString().padLeft(2, '0')}'
      '${tanggal.day.toString().padLeft(2, '0')}';

  static DateTime _tanggal(DateTime waktu) =>
      DateTime(waktu.year, waktu.month, waktu.day);
}
