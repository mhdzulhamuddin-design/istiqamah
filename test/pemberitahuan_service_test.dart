import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/notifications/pemberitahuan_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await PemberitahuanService.instance.muat(paksa: true);
  });

  Pemberitahuan entri(String id, {DateTime? waktu}) => Pemberitahuan(
        id: id,
        judul: 'Judul $id',
        isi: 'Isi $id',
        waktu: waktu ?? DateTime.now(),
        jenis: JenisPemberitahuan.waktuSholat,
        rute: '/prayer-times',
      );

  test('entri ganda tidak ditambahkan dua kali', () async {
    final service = PemberitahuanService.instance;
    final p = entri('sholat-uji');

    await service.tambahBanyak([p]);
    await service.tambahBanyak([p]);

    expect(service.daftar.value.length, 1);
    expect(service.belumDibaca.value, 1);
  });

  test('lencana mengikuti status dibaca', () async {
    final service = PemberitahuanService.instance;
    await service.tambahBanyak([
      entri('satu', waktu: DateTime.now().subtract(const Duration(minutes: 2))),
      entri('dua', waktu: DateTime.now().subtract(const Duration(minutes: 1))),
    ]);

    expect(service.belumDibaca.value, 2);

    await service.tandaiDibaca('satu');
    expect(service.belumDibaca.value, 1);

    await service.tandaiSemuaDibaca();
    expect(service.belumDibaca.value, 0);
    expect(service.daftar.value.every((p) => p.dibaca), isTrue);
  });

  test('hapus satu entri menghilangkan dari daftar dan lencana', () async {
    final service = PemberitahuanService.instance;
    await service.tambahBanyak([
      entri('satu'),
      entri('dua'),
    ]);

    expect(service.belumDibaca.value, 2);

    await service.hapus('satu');

    expect(service.daftar.value.length, 1);
    expect(service.daftar.value.single.id, 'dua');
    expect(service.belumDibaca.value, 1);
  });

  test('sinkronisasi jadwal hanya mencatat waktu yang sudah lewat', () async {
    final service = PemberitahuanService.instance;
    final sekarang = DateTime.now();

    // 00:00 selalu sudah lewat (atau tepat sekarang), sehingga entri Subuh
    // pasti tercatat tanpa bergantung pada jam saat pengujian dijalankan.
    await service.sinkronkanJadwalSholat(<String, String>{
      'Subuh': '00:00',
    });

    expect(
      service.daftar.value.any((p) => p.id.endsWith('-Subuh')),
      isTrue,
    );
    expect(
      service.daftar.value.single.waktu.isAfter(sekarang),
      isFalse,
    );
  });

  test('pemberitahuan hari sebelumnya ditandai dibaca saat sinkronisasi',
      () async {
    final service = PemberitahuanService.instance;
    await service.tambahBanyak([
      entri(
        'lama',
        waktu: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);

    expect(service.belumDibaca.value, 1);

    await service.sinkronkanJadwalSholat(<String, String>{'Subuh': '00:00'});

    final lama = service.daftar.value.firstWhere((p) => p.id == 'lama');
    expect(lama.dibaca, isTrue);
  });
}
