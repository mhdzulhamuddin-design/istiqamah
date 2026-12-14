import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Bintang milik akun yang sedang masuk.
///
/// Disimpan sebagai field `bintang` pada `users/{uid}`. Tanpa akun, total
/// selalu 0 dan tidak ada penambahan yang disimpan.
class StarService {
  StarService({
    FirebaseFirestore? firestore,
    String? Function()? uid,
  })  : _firestore = firestore,
        _uid = uid ?? (() => FirebaseAuth.instance.currentUser?.uid);

  static final StarService instance = StarService();

  static const int bintangPerCheckIn = 10;

  final FirebaseFirestore? _firestore;
  final String? Function() _uid;

  final ValueNotifier<int> total = ValueNotifier<int>(0);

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
      total.value = 0;
      return;
    }
    try {
      final doc = await _db.collection('users').doc(uid).get();
      final nilai = doc.data()?['bintang'];
      total.value = nilai is int ? nilai : 0;
    } catch (e) {
      debugPrint('Bintang gagal dimuat: $e');
      total.value = 0;
    }
  }

  Future<void> tambah([int jumlah = bintangPerCheckIn]) =>
      _ubah(total.value + jumlah);

  Future<void> kurangi([int jumlah = bintangPerCheckIn]) async {
    final baru = total.value - jumlah;
    await _ubah(baru < 0 ? 0 : baru);
  }

  Future<void> _ubah(int nilai) async {
    final uid = _uidSekarang;
    if (uid == null) {
      // Tanpa akun tidak ada bintang yang disimpan.
      total.value = 0;
      return;
    }
    total.value = nilai;
    try {
      await _db.collection('users').doc(uid).set(
            {'bintang': nilai},
            SetOptions(merge: true),
          );
    } catch (e) {
      debugPrint('Bintang gagal disimpan: $e');
    }
  }
}
