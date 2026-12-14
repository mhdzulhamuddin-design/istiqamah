import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/settings_provider.dart';

void main() {
  test('tema header bawaalan adalah emerald', () {
    final settings = SettingsProvider();
    expect(settings.headerTheme.value, 'emerald');
    expect(settings.headerThemeName, 'Hijau Emerald');
  });

  test('kunci tema bawaan benar-benar ada di daftar tema', () {
    // Sebelumnya tes ini mengunci jumlah tema dengan angka tetap, jadi
    // setiap tema baru langsung menggagalkan tes tanpa alasan yang jelas.
    // Yang benar dijaga adalah kuncinya selalu tersedia, bukan jumlahnya.
    expect(
      SettingsProvider.headerThemes.containsKey('emerald'),
      isTrue,
      reason: 'kunci "emerald" tidak ada di daftar tema',
    );
    for (final kunci in SettingsProvider.headerThemes.keys) {
      expect(kunci, isNotEmpty);
      expect(
        SettingsProvider.headerThemes[kunci]!['name'],
        isA<String>(),
        reason: 'tema "$kunci" tidak punya nama',
      );
    }
  });

  test('gradien header mengikuti tema terpilih', () {
    final settings = SettingsProvider();
    settings.headerTheme.value = 'purple';
    expect(settings.headerPrimary, const Color(0xFF6A1B9A));
    expect(settings.headerGradient.colors.first, const Color(0xFF6A1B9A));
    settings.headerTheme.value = 'emerald';
  });
}
