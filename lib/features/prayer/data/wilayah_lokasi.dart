import 'package:indonesia_regions/indonesia_regions.dart';

/// Satu pilihan lokasi yang bisa dipilih pengguna.
class PilihanLokasi {
  const PilihanLokasi({
    required this.nama,
    required this.detail,
    required this.lat,
    required this.lng,
    required this.tersimpan,
  });

  /// Nama kabupaten/kota atau kecamatan yang ditampilkan.
  final String nama;

  /// Konteks provinsi/kabupaten supaya nama yang sama tidak membingungkan.
  final String detail;

  /// Koordinat untuk Aladhan. Untuk kecamatan memakai titik kabupaten.
  final double lat;
  final double lng;

  /// Teks yang disimpan ke `prayer_location`.
  final String tersimpan;
}

/// Menggabungkan daftar wilayah resmi (provinsi → kabupaten/kota → kecamatan)
/// dengan koordinat yang sudah ada di aplikasi.
///
/// Data nama berasal dari paket `indonesia_regions` (offline, seluruh
/// Indonesia). Koordinat kecamatan memakai titik pusat kabupatennya; untuk
/// shalat ini sudah cukup karena beda waktu antar kecamatan dalam satu
/// kabupaten hanya beberapa detik.
class WilayahLokasi {
  WilayahLokasi(this._koordinatTersedia);

  final List<Map<String, dynamic>> _koordinatTersedia;

  late final Map<String, ({double lat, double lng})> _petaKoordinat = {
    for (final kota in _koordinatTersedia)
      _kunci(kota['name'].toString()): (
        lat: (kota['lat'] as num).toDouble(),
        lng: (kota['lng'] as num).toDouble(),
      ),
  };

  /// Titik pusat tiap provinsi. Dipakai kalau nama kabupaten belum punya
  /// koordinat di daftar lama.
  static const Map<String, ({double lat, double lng})> _pusatProvinsi = {
    '11': (lat: 5.5483, lng: 95.3238),
    '12': (lat: 3.5952, lng: 98.6722),
    '13': (lat: -0.9471, lng: 100.4172),
    '14': (lat: 0.5071, lng: 101.4478),
    '15': (lat: -1.6101, lng: 103.6131),
    '16': (lat: -2.9761, lng: 104.7754),
    '17': (lat: -3.8004, lng: 102.2655),
    '18': (lat: -5.4200, lng: 105.2600),
    '19': (lat: -2.1300, lng: 106.1100),
    '21': (lat: 0.9186, lng: 104.4467),
    '31': (lat: -6.2088, lng: 106.8456),
    '32': (lat: -6.9175, lng: 107.6191),
    '33': (lat: -6.9667, lng: 110.4167),
    '34': (lat: -7.7956, lng: 110.3695),
    '35': (lat: -7.2575, lng: 112.7521),
    '36': (lat: -6.1200, lng: 106.1500),
    '51': (lat: -8.6500, lng: 115.2200),
    '52': (lat: -8.5500, lng: 116.0700),
    '53': (lat: -10.1700, lng: 123.6200),
    '61': (lat: -0.0263, lng: 109.3425),
    '62': (lat: -2.2136, lng: 113.9108),
    '63': (lat: -3.3200, lng: 114.5900),
    '64': (lat: -0.5000, lng: 117.1500),
    '65': (lat: 2.8400, lng: 117.3700),
    '71': (lat: 1.4700, lng: 124.8400),
    '72': (lat: -0.9000, lng: 119.8000),
    '73': (lat: -3.9800, lng: 122.5100),
    '74': (lat: -5.1400, lng: 119.4300),
    '75': (lat: -2.6700, lng: 119.3800),
    '81': (lat: -3.6500, lng: 128.1900),
    '82': (lat: 0.7200, lng: 127.5600),
    '91': (lat: -2.5400, lng: 140.7000),
    '92': (lat: -0.8600, lng: 134.0600),
    '93': (lat: -8.5000, lng: 140.4000),
    '94': (lat: -3.3700, lng: 135.5000),
    '95': (lat: -4.1000, lng: 138.9500),
    '96': (lat: -0.8800, lng: 131.4500),
  };

  /// Seluruh kabupaten/kota dan kecamatan di Indonesia.
  List<PilihanLokasi> semua() {
    final hasil = <PilihanLokasi>[];
    for (final provinsi in IndonesiaRegions.getProvinces()) {
      final pusat = _pusatProvinsi[provinsi.id] ?? (lat: -2.0, lng: 118.0);
      for (final kabupaten in IndonesiaRegions.getRegencies(provinsi.id)) {
        final koordinat = _koordinatKabupaten(kabupaten.displayName) ?? pusat;
        hasil.add(
          PilihanLokasi(
            nama: kabupaten.displayName,
            detail: provinsi.displayName,
            lat: koordinat.lat,
            lng: koordinat.lng,
            tersimpan: kabupaten.displayName,
          ),
        );
        for (final kecamatan in IndonesiaRegions.getDistricts(kabupaten.id)) {
          hasil.add(
            PilihanLokasi(
              nama: kecamatan.displayName,
              detail: '${kabupaten.displayName}, ${provinsi.displayName}',
              lat: koordinat.lat,
              lng: koordinat.lng,
              tersimpan: '${kecamatan.displayName}, ${kabupaten.displayName}',
            ),
          );
        }
      }
    }
    return hasil;
  }

  ({double lat, double lng})? _koordinatKabupaten(String nama) =>
      _petaKoordinat[_kunci(nama)] ??
      _petaKoordinat[_kunci(nama.replaceFirst('Kabupaten ', 'Kab. '))] ??
      _petaKoordinat[_kunci(nama.replaceFirst('Kota ', ''))];

  /// Samakan bentuk nama dari paket (`Kabupaten Simeulue`) dengan daftar lama
  /// (`Kab. Simeulue`, `Simeulue`).
  static String _kunci(String nama) {
    var hasil = nama.toLowerCase().trim();
    hasil = hasil.replaceAll('kabupaten ', 'kab. ');
    hasil = hasil.replaceAll('kota administrasi ', '');
    hasil = hasil.replaceAll('kota ', '');
    hasil = hasil.replaceAll(RegExp(r'\s+'), ' ');
    return hasil;
  }
}
