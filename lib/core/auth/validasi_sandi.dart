/// Aturan kata sandi kuat yang dipakai saat daftar dan ganti kata sandi.
///
/// Sengaja tidak dipakai di halaman masuk: pengguna lama mungkin punya sandi
/// yang dibuat sebelum aturan ini ada, dan memaksa aturan baru di sana hanya
/// akan mengunci mereka dari akunnya sendiri.
class AturanSandi {
  const AturanSandi(this.label, this._cocok);

  final String label;
  final bool Function(String) _cocok;

  bool cocok(String nilai) => _cocok(nilai);
}

final List<AturanSandi> aturanSandiKuat = <AturanSandi>[
  AturanSandi('Minimal 8 karakter', (s) => s.length >= 8),
  AturanSandi('Ada huruf kapital', (s) => s.contains(RegExp(r'[A-Z]'))),
  AturanSandi('Ada huruf kecil', (s) => s.contains(RegExp(r'[a-z]'))),
  AturanSandi('Ada angka', (s) => s.contains(RegExp(r'[0-9]'))),
  AturanSandi('Ada simbol', (s) => s.contains(RegExp(r'[^A-Za-z0-9]'))),
];

/// Pesan galat pertama untuk sandi yang belum kuat, atau null bila valid.
String? galatSandiKuat(String nilai) {
  final bersih = nilai.trim();
  if (bersih.isEmpty) return 'Kata sandi wajib diisi.';
  final belum = aturanSandiKuat
      .where((aturan) => !aturan.cocok(bersih))
      .map((aturan) => aturan.label)
      .toList();
  if (belum.isEmpty) return null;
  return 'Belum memenuhi: ${belum.join(', ')}.';
}

/// Jumlah aturan yang terpenuhi, 0..5.
int skorSandi(String nilai) =>
    aturanSandiKuat.where((aturan) => aturan.cocok(nilai)).length;

/// Label singkat untuk indikator kekuatan.
String labelKekuatanSandi(int skor) => switch (skor) {
      0 => 'Belum diisi',
      1 => 'Sangat lemah',
      2 => 'Lemah',
      3 => 'Cukup',
      4 => 'Kuat',
      _ => 'Sangat kuat',
    };
