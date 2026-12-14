import 'package:flutter_test/flutter_test.dart';
import 'package:quranku/features/support/support_pages.dart';

/// Penjaga rilis untuk alamat surel yang tertanam di aplikasi.
///
/// Alasan
/// ======
///
/// Aplikasi memakai surel untuk membuka aplikasi email pengguna. Alamat itu
/// ditulis langsung di [kFeedbackEmail].
///
/// Dua masalah kalau alamatnya salah atau tidak bisa dihubungi:
///
/// 1. Play Console menolak privacy policy tanpa kontak yang bisa dihubungi.
///    Privacy policy adalah syarat untuk mengaktifkan bagian Data Safety, jadi
///    alamat yang salah menghentikan seluruh pengisian formulir.
/// 2. Tombol di aplikasi jadi tidak berguna bagi pengguna.
///
/// BENTUK ALAMAT YANG DITERIMA
/// =============================
///
/// Alamat TIDAK harus memakai domain berbayar. Play Store tidak mensyaratkan
/// domain milik sendiri. Google account yang sudah dipakai sehari-hari juga
/// sah, asal benar-benar bisa dibaca orang.
///
/// Yang tidak boleh: alamat placeholder, atau alamat yang tidak dimiliki siapa
/// pun. Itu yang dicek tes ini.
///
/// Tes ini SENGAJA GAGAL selama alamatnya masih placeholder. Itu disengaja:
/// ini penanda ada yang belum selesai dan tidak boleh lolos ke rilis. Setelah
/// alamat sebenarnya diisi, tes ini lulus tanpa perlu diubah.
///
/// Kalau tes ini gagal, perbaikannya ada di [kFeedbackEmail], bukan di sini.
void main() {
  test('alamat surel bukan placeholder lama', () {
    expect(
      kFeedbackEmail,
      isNot(contains('quranku.app')),
      reason: 'Alamat masih memakai domain lama. Ganti kFeedbackEmail di '
          'lib/features/support/support_pages.dart dengan alamat surel yang '
          'benar-benar Anda pakai. Google account biasa sudah cukup, tidak '
          'perlu domain berbayar. Play akan menolak privacy policy yang '
          'kontaknya tidak bisa dihubungi.',
    );
  });

  test('alamat surel bentuknya valid', () {
    // Cukup longgar untuk menangkap salah ketik, cukup ketat untuk menangkap
    // teks yang tertinggal.
    expect(
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(kFeedbackEmail),
      isTrue,
      reason: 'kFeedbackEmail bukan alamat surel yang wajar: $kFeedbackEmail',
    );
  });

  test('alamat surel bukan contoh atau cadangan', () {
    // Kalau salah satu muncul di alamat, hampir pasti itu placeholder dan
    // bukan alamat yang benar-benar dipakai.
    final contoh = <String>[
      'contoh',
      'example',
      'placeholder',
      'noreply',
      'no-reply',
      'todo',
      'isi',
      'ganti',
      'dummy',
      'xxx@',
    ];
    for (final kata in contoh) {
      expect(
        kFeedbackEmail.toLowerCase(),
        isNot(contains(kata)),
        reason: 'kFeedbackEmail masih memuat kata "$kata", jadi placeholder: '
            '$kFeedbackEmail',
      );
    }
  });
}
