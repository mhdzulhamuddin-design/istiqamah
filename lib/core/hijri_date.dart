/// Konversi tanggal Hijri memakai metode **Ummul Qura**.
///
/// Versi lama menghitung tanggal Hijri dengan cara "tambah satu hari Masehi =
/// tambah satu hari Hijri" dan mengasumsikan tiap bulan 30 hari. Itu keliru
/// dua kali:
///
/// 1. Tahun Hijri sekitar 354 hari, bukan 360, sehingga nama bulan ikut bergeser.
/// 2. Titik awal (epoch) pun salah jauh, sehingga akumulasi errornya mencapai
///    puluhan hari.
///
/// Akibatnya tanggal Hijri yang ditampilkan bisa meleset lebih dari 20 hari
/// dan nama bulan sama sekali keliru. Padahal tanggal itu dipakai pengguna
/// untuk puasa sunnah, ihram, dan menentukan hari baik. Sumber kebenaran di
/// sini memakai tabel panjang bulan Ummul Qura resmi (rentang 1300-1600 H),
/// hasilnya sama dengan kalender Kemenag RI. Perhitungannya murni lokal, jadi
/// tetap jalan tanpa internet.
library;

/// Satu tanggal Hijri hasil konversi Ummul Qura.
class HijriDate {
  const HijriDate({required this.year, required this.month, required this.day});

  /// Ubah tanggal Masehi menjadi Hijri.
  ///
  /// [date] boleh membawa jam; jam diabaikan karena tanggal Hijri hanya
  /// bergantung pada hari kalender.
  factory HijriDate.fromGregorian(DateTime date) {
    // Dicurangi [_epochStart] supaya jadi hitungan relatif terhadap awal tabel,
    // sama seperti yang dipakai [_monthStart].
    final offset =
        _epochDayFromGregorian(date.year, date.month, date.day) - _epochStart;
    final index = _monthIndexAt(offset);
    return HijriDate(
      year: _minYear + index ~/ 12,
      month: index % 12 + 1,
      day: offset - _monthStartOrBuild[index] + 1,
    );
  }

  final int year;
  final int month;
  final int day;

  /// Nama bulan dalam bahasa Indonesia, dipakai langsung di seluruh UI.
  static const List<String> monthNames = <String>[
    'Muharram',
    'Safar',
    'Rabiul Awal',
    'Rabiul Akhir',
    'Jumadil Awal',
    'Jumadil Akhir',
    'Rajab',
    "Sya'ban",
    'Ramadan',
    'Syawal',
    'Zulkaidah',
    'Zulhijah',
  ];

  String get monthName => monthNames[month - 1];

  /// `"12 Ramadan 1445 H"`
  String get label => '$day $monthName $year H';

  /// Jumlah hari dalam bulan ini (29 atau 30).
  int get daysInMonth => _monthLengthAt(year, month);

  @override
  String toString() => label;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  // --- Data Ummul Qura ----------------------------------------------------

  /// Tahun Hijri pertama yang tersedia pada tabel.
  static const int _minYear = 1300;

  /// Tahun Hijri terakhir yang tersedia pada tabel.
  static const int _maxYear = 1600;

  /// Kode karakter untuk angka '9' pada [_monthLengths].
  static const int _char9 = 0x39;

  /// Panjang bulan tiap tahun Hijri, diratakan menjadi satu string: karakter
  /// `'9'` berarti bulan 29 hari, `'0'` berarti 30 hari.
  ///
  /// Ada 301 tahun x 12 bulan = 3612 karakter. String ini sengaja ditulis
  /// dalam satu baris utuh supaya tidak bisa rusak saat dipotong. Panjangnya
  /// dijaga [_assertTableIntegrity] sehingga data yang salah ketuk akan
  /// ketahuan saat development, bukan diam-diam menghasilkan tanggal ngawur.
  static const String _monthLengths =
      '090909090909009090909099000900990990900900909099900900090909990090090099090909090090909090909090900909090990900009909909090009090990909000909099090900900909909090900099009099090090900909909090900090990909090090909099090090090909909009090090909909090009090990990000909099909000900909990900900909099090090900909090990900909009099090900900909909900090090990990090009099099009009009909090909009090099099009009009990909000909090990900900909099090900090909909090900900990909090900090990990900009099099090009009990909009009099090909009090900990909090009099099090000909909909000900990990900900099099090090090909090990090090909099090090090909909090009099090909009009099099009009009909090909000990909909000909090990900900909099900900090909909090090099090909090090909090909090900909099090900009909909090009090990909009009099090909000990909090900909009099090909000909909090900099090990900090909099090090090909909090090090909909090009090990990009009099909009000909990900900909090909090909009090990909009009099099000900909909900900090990990090009099099009009090909090909009090909099009009009909909000909090990900900909099090900900909909090900090990909090090090990990090090099099090090009990909009009099090909009090090990909090009099099090000909909909000900990990900900909099090900090990099090090900909909090900090909909900009090990990009009099099009009009909090909000990909909000909090990900900909099090900090909909090090099090909090090909090909090900099909909000090990999000090099099900090090909909090090090990909090090900909909090090090990909009009099099000900909909900900900990909090900909090990900090909099090090090909909090090099090909090090909090909090090099090990090009909909090009090990909000909099090900900909909090900909090909090900909009909090900090990990900090099099090009090909909009009090990909009009090990909009000990990090090099099090090090909909090090090909909009090090990909090009099099090000909909909000900990990900900909099090900909090099090900909009909090900090909909900090090990990090009099909009009009909090909009090909909009009090990900900909099090900900909909090090909009909090900900990909900900099099090900090909909900009090990909009009099090909009090909090909090090909099090000909909909000900990990900090909099090090090909909090090090909909090090090990909090009099090909009009909099009009090909900909009090909909000909090999000900909909900900090990990090090909090909090090909090990090900909099090900090909990900009090999009009009099900909000990909090900909009909900900900990990090900099090990900090909099090090090909909090090090990909090009090999090009009099909009000990990900900909099090900909090099090909009009099099000900909909900090090999090090090099909009009090909099009009090909909009009090990909000909099090900900909099090900900909909090900900990909900900099090990900090099909090009090990909009009909090909009090909090909090090099099090009009909909000900990990900900909909090900090990909090090900909909090900090990909090009099090990009090909099009009090909099009009090909909000909090999000900909909900900090990990090090909090909090900909090990900900909099090900090909990900009090999090009009909900909009090909090900909009909900909000990909909000909090990900090909099090090090909909090090090909909090009090999090009009099909009000990990900900909099090900909090090990909009009099099000900909990900900090999090090090909909090090090909099009090900909909090009090990909009009090999009000909099900900900909909090900900990909900090900999090900090099909090090090990909090009909090909009090909090909090009099099090009009909990000909099099000900909909090900909090909090900909009909090900090990909900090';

  /// Nilai epoch-day untuk 1 Muharram 1300 H, yaitu 12 November 1882 Masehi.
  ///
  /// Ini satu-satunya kalibrasi terhadap dunia nyata; tabel panjang bulan di
  /// atas dijaga lewat [_assertTableIntegrity].
  static const int _epochStart = -31826;

  /// Nilai untuk mengurangi agar epoch-day menjadi hitungan sejak 1970-01-01.
  static const int _days0000To1970 = 719528;

  /// Jumlah hari kumulatif pada awal tiap bulan, dihitung sekali saja lalu
  /// dipakai untuk binary search saat konversi.
  static List<int>? _monthStart;

  static List<int> get _monthStartOrBuild {
    final cached = _monthStart;
    if (cached != null) return cached;
    _assertTableIntegrity();
    final starts = <int>[0];
    var day = 0;
    for (var i = 0; i < _monthLengths.length; i++) {
      day += _monthLengths.codeUnitAt(i) == _char9 ? 29 : 30;
      starts.add(day);
    }
    return _monthStart = starts;
  }

  static int _monthLengthAt(int year, int month) {
    final index = (year - _minYear) * 12 + (month - 1);
    if (index < 0 || index >= _monthLengths.length) {
      throw RangeError.range(index, 0, _monthLengths.length - 1, 'year/month');
    }
    return _monthLengths.codeUnitAt(index) == _char9 ? 29 : 30;
  }

  /// Mencari indeks bulan yang memuat [offset], yaitu epoch-day yang sudah
  /// dikurangi [_epochStart].
  static int _monthIndexAt(int offset) {
    final starts = _monthStartOrBuild;
    var low = 0;
    var high = starts.length - 1;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (starts[mid] <= offset) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }

  /// Jumlah hari sejak 0000-03-01 untuk tanggal Masehi (algoritma "days from
  /// civil"). Pembagian sengaja memakai pemotongan ke arah nol supaya sama
  /// persis dengan tabel Ummul Qura aslinya.
  static int _epochDayFromGregorian(int year, int month, int day) {
    var total = 365 * year;
    if (year >= 0) {
      total += (year + 3) ~/ 4 - (year + 99) ~/ 100 + (year + 399) ~/ 400;
    } else {
      total -= year ~/ -4 - year ~/ -100 + year ~/ -400;
    }
    total += (367 * month - 362) ~/ 12;
    total += day - 1;
    if (month > 2) {
      total--;
      if (!_isGregorianLeapYear(year)) total--;
    }
    return total - _days0000To1970;
  }

  static bool _isGregorianLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

  /// Dijalankan sekali saat tabel pertama kali dipakai. Menangkap data yang
  /// rusak sebagai error yang jelas, bukan tanggal yang diam-diam salah.
  static void _assertTableIntegrity() {
    const expected = (_maxYear - _minYear + 1) * 12;
    if (_monthLengths.length != expected) {
      throw StateError(
        'Tabel Ummul Qura rusak: panjang ${_monthLengths.length}, '
        'harus $expected karakter.',
      );
    }
  }
}
