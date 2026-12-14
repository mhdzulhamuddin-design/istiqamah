import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../services/exact_alarm_status.dart';

/// Peringatan yang muncul di halaman Pengingat Sholat ketika perangkat tidak
/// mengizinkan alarm tepat waktu.
///
/// Latar belakang
/// ---------------
///
/// Aplikasi diam-diam memakai mode alarm "tidak tepat waktu" saat izinnya tidak
/// ada. Mode itu mengelompokkan notifikasi supaya hemat baterai, sehingga
/// notifikasi sholat bisa terlambat sampai satu jam.
///
/// Dua hal yang membuat masalah ini mudah hilang dari pandangan:
///
/// 1. **Saat aplikasi terbuka, Android memberi pengecualian sementara.**
///    Notifikasi lalu menyala tepat pada waktunya, jadi pengujian dengan
///    aplikasi terbuka selalu berhasil dan masalahnya tidak terlihat.
/// 2. **Tidak ada halaman lain yang menampilkan status izin ini.**
///    Pengguna tidak punya cara mencari tahu penyebabnya.
///
/// Akibatnya laporan yang masuk berbunyi "notifikasi adzan tidak keluar" atau
/// "notifikasi kadang telat", sementara penjadwalan di kodenya sudah benar.
/// Tanpa peringatan di layar, pengguna menyimpulkan aplikasinya rusak.
///
/// Widget ini menutup kedua celah itu: statusnya terlihat, dan perbaikannya
/// bisa dilakukan dalam dua ketukan.

class PeringatanAlarm extends StatelessWidget {
  const PeringatanAlarm({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: const Color(0xFFFFC46B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.alarm_off_outlined,
                color: Color(0xFF9A5B00),
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  ExactAlarmStatus.judulPeringatan,
                  style: TextStyle(
                    color: Color(0xFF7A4700),
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ExactAlarmStatus.pesanPeringatan(),
            style: const TextStyle(
              color: Color(0xFF7A4700),
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              FilledButton.icon(
                onPressed: () async {
                  await ExactAlarmStatus.bukaSetelanAplikasi();
                  // Pengguna kembali dari Setelan mungkin sudah mengaktifkan
                  // izinnya, jadi status dicek ulang supaya peringatan hilang
                  // sendiri tanpa perlu memuat ulang halaman.
                  // Status dicek ulang setelah pengguna kembali dari Setelan, jadi ada await
                  // kedua di sini. Mounted diperiksa lagi setelah await itu
                  // karena widget bisa dilepas saat pengguna sedang di luar
                  // aplikasi, dan memakai context yang sudah tidak berlaku
                  // akan melempar galat.
                  if (!context.mounted) return;
                  final sekarangBoleh = await ExactAlarmStatus.status();
                  if (sekarangBoleh && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Izin alarm sudah aktif.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: const Text('Buka Setelan'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF9A5B00),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  textStyle: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: () {},
                child: Text(
                  'Nanti saja',
                  style: TextStyle(
                    color: mutedTextColor(context),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
