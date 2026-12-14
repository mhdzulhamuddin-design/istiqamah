import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Check-in harian milik akun yang sedang masuk.
///
/// Data disimpan di `users/{uid}/check_in/{yyyy-MM-dd}` — bukan di perangkat —
/// supaya mengikuti akun saat pengguna berpindah HP. Tanpa akun, daftar
/// check-in kosong dan tidak ada yang bisa disimpan.
class CheckInService {
  CheckInService({
    FirebaseFirestore? firestore,
    String? Function()? uid,
  })  : _firestore = firestore,
        _uid = uid ?? (() => FirebaseAuth.instance.currentUser?.uid);

  static final CheckInService instance = CheckInService();

  static const String _koleksi = 'check_in';

  final FirebaseFirestore? _firestore;
  final String? Function() _uid;

  final ValueNotifier<int> versi = ValueNotifier<int>(0);

  Set<String> _tanggal = <String>{};

  static String kunci(DateTime tanggal) =>
      '${tanggal.year.toString().padLeft(4, '0')}-'
      '${tanggal.month.toString().padLeft(2, '0')}-'
      '${tanggal.day.toString().padLeft(2, '0')}';

  String? get _uidSekarang {
    try {
      return _uid();
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  Future<void> muat() async {
    final uid = _uidSekarang;
    if (uid == null) {
      _tanggal = <String>{};
      versi.value++;
      return;
    }
    try {
      final snap = await _db.collection('users').doc(uid).collection(_koleksi).get();
      _tanggal = snap.docs.map((d) => d.id).toSet();
    } catch (e) {
      debugPrint('CheckIn gagal dimuat: $e');
      _tanggal = <String>{};
    }
    versi.value++;
  }

  bool sudah(DateTime tanggal) => _tanggal.contains(kunci(tanggal));

  Set<String> get semua => Set<String>.unmodifiable(_tanggal);

  /// Jumlah hari berturut-turut sampai hari ini (atau kemarin bila hari ini
  /// belum check-in, agar streak tidak putus di pagi hari).
  int streak({DateTime? now}) {
    final hariIni = now ?? DateTime.now();
    var cursor = DateTime(hariIni.year, hariIni.month, hariIni.day);
    if (!sudah(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var hitung = 0;
    while (sudah(cursor)) {
      hitung++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return hitung;
  }

  /// Mengembalikan `true` bila berhasil menandai check-in. Tanpa akun atau
  /// saat gagal menulis, mengembalikan `false`.
  Future<bool> toggle(DateTime tanggal) async {
    final uid = _uidSekarang;
    if (uid == null) return false;

    final k = kunci(tanggal);
    final referensi =
        _db.collection('users').doc(uid).collection(_koleksi).doc(k);
    final ditambah = !_tanggal.contains(k);
    try {
      if (ditambah) {
        await referensi.set({'tanggal': k});
        _tanggal.add(k);
      } else {
        await referensi.delete();
        _tanggal.remove(k);
      }
      versi.value++;
      return ditambah;
    } catch (e) {
      debugPrint('CheckIn gagal disimpan: $e');
      return false;
    }
  }
}
