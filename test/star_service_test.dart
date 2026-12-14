import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/activity/star_service.dart';

void main() {
  test('check-in menambah 10 bintang per akun', () async {
    final db = FakeFirebaseFirestore();
    final service = StarService(firestore: db, uid: () => 'user-1');
    await service.muat();
    expect(service.total.value, 0);

    await service.tambah();
    await service.tambah();
    expect(service.total.value, 20);

    await service.muat();
    expect(service.total.value, 20);

    // Akun lain tidak melihat bintang akun pertama.
    final lain = StarService(firestore: db, uid: () => 'user-2');
    await lain.muat();
    expect(lain.total.value, 0);
  });

  test('pembatalan mengurangi bintang dan tidak minus', () async {
    final service = StarService(
      firestore: FakeFirebaseFirestore(),
      uid: () => 'user-1',
    );
    await service.tambah();
    await service.kurangi();
    expect(service.total.value, 0);
    await service.kurangi();
    expect(service.total.value, 0);
  });

  test('tanpa akun bintang selalu 0', () async {
    final db = FakeFirebaseFirestore();
    // Data lama di Firestore tidak boleh dipakai saat tidak ada akun.
    await db.collection('users').doc('user-1').set({'bintang': 30});

    final service = StarService(firestore: db, uid: () => null);
    await service.muat();
    expect(service.total.value, 0);

    await service.tambah();
    expect(service.total.value, 0);
    await service.tambah(5);
    expect(service.total.value, 0);
    await service.kurangi();
    expect(service.total.value, 0);
  });
}
