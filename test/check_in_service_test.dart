import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/activity/check_in_service.dart';

void main() {
  test('kunci tanggal memakai format yyyy-MM-dd', () {
    expect(CheckInService.kunci(DateTime(2026, 12, 3)), '2026-12-03');
    expect(CheckInService.kunci(DateTime(2026, 1, 9)), '2026-01-09');
  });

  test('check-in disimpan ke Firestore milik akun', () async {
    final db = FakeFirebaseFirestore();
    final service = CheckInService(firestore: db, uid: () => 'user-1');
    final hari = DateTime(2026, 12, 3);

    await service.muat();
    expect(service.sudah(hari), isFalse);

    expect(await service.toggle(hari), isTrue);
    await service.muat();
    expect(service.sudah(hari), isTrue);
    expect(service.semua, contains('2026-12-03'));

    // Akun lain tidak melihat check-in akun pertama.
    final lain = CheckInService(firestore: db, uid: () => 'user-2');
    await lain.muat();
    expect(lain.sudah(hari), isFalse);
  });

  test('tanpa akun tidak ada check-in', () async {
    final service = CheckInService(
      firestore: FakeFirebaseFirestore(),
      uid: () => null,
    );
    await service.muat();
    expect(service.semua, isEmpty);
    expect(await service.toggle(DateTime.now()), isFalse);
    expect(service.semua, isEmpty);
  });

  test('streak menghitung hari berturut-turut', () async {
    final service = CheckInService(
      firestore: FakeFirebaseFirestore(),
      uid: () => 'user-1',
    );
    final hariIni = DateTime(2026, 12, 3);
    await service.toggle(hariIni);
    await service.toggle(hariIni.subtract(const Duration(days: 1)));
    await service.toggle(hariIni.subtract(const Duration(days: 2)));
    await service.muat();

    expect(service.streak(now: hariIni), 3);
  });
}
