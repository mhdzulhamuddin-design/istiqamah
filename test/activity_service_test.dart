import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/activity/activity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sistem Istiqamah memakai catatan aktivitas harian yang sudah ada. Yang
/// dijaga di sini: tanggal aktif dihitung sekali per hari dan rentang terbaik
/// dikenali walaupun field-nya berbeda-beda.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'activity_2026-11-18_quran': 5,
      'activity_2026-11-19_dzikir': 33,
      'activity_2026-11-20_murottal': 90,
      'activity_2026-11-20_quran': 1,
      'activity_2026-11-22_quran': 0,
    });
  });

  test('tanggal aktif dikumpulkan dari semua field ibadah', () async {
    final aktif = await ActivityService.tanggalAktif();
    expect(
      aktif,
      containsAll(<String>['2026-11-18', '2026-11-19', '2026-11-20']),
    );
    expect(aktif, isNot(contains('2026-11-22')));
  });

  test('streak terbaik dihitung dari rentang hari berturut-turut', () async {
    expect(await ActivityService.bestStreak(), 3);
  });
}
