import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/core/qari_catalog.dart';

void main() {
  group('katalog qari', () {
    test('memakai ID yang benar-benar ada di EveryAyah', () {
      // Dua ID ini sebelumnya salah dan selalu dijawab 403 oleh CDN.
      expect(qariByLabel('Saud Ash-Shuraim').everyAyahId, 'ar.saoodshuraym');
      expect(qariByLabel('Maher Al-Muaiqly').everyAyahId, 'ar.mahermuaiqly');
      expect(
        qariByLabel('Mishary Rashid Alafasy').everyAyahId,
        'ar.alafasy',
      );
      expect(
        qariByLabel('Abdul Basit').everyAyahId,
        'ar.abdulbasitmurattal',
      );
    });

    test('nama tak dikenal jatuh ke qari default', () {
      expect(qariByLabel('Tidak Ada').everyAyahId, defaultQari.everyAyahId);
    });

    test('qariById mengembalikan null untuk ID lama/tak dikenal', () {
      expect(qariById('ar.saudashuraim'), isNull);
      expect(qariById('ar.saoodshuraym')?.label, 'Saud Ash-Shuraim');
    });

    test('URL EveryAyah memakai nomor ayat global', () {
      expect(
        defaultQari.everyAyahUrl(64, 8),
        'https://cdn.islamic.network/quran/audio/64/ar.alafasy/8.mp3',
      );
    });

    test('URL cadangan memakai nomor surah + ayat tiga digit', () {
      expect(
        defaultQari.backupUrl(2, 255),
        'https://audio.qurancdn.com/Alafasy/mp3/002255.mp3',
      );
      expect(
        qariByLabel('Abdul Basit').backupUrl(1, 1),
        'https://audio.qurancdn.com/AbdulBaset/Murattal/mp3/001001.mp3',
      );
      // Maher belum punya CDN cadangan.
      expect(qariByLabel('Maher Al-Muaiqly').backupUrl(1, 1), isNull);
    });
  });
}
