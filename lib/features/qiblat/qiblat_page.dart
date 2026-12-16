import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme.dart';
import '../../core/app_features.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/app_header.dart';
import '../../shared/widgets/modern_card.dart';

/// Halaman arah kiblat.
///
/// Sudut kiblat dihitung dari koordinat lokasi yang dipakai halaman Jadwal
/// Shalat, lalu dibandingkan dengan arah kompas perangkat. Tidak ada angka
/// lokasi atau arah yang ditulis tetap untuk pengguna tertentu.
class QiblatPage extends StatefulWidget {
  const QiblatPage({super.key});

  @override
  State<QiblatPage> createState() => _QiblatPageState();
}

class _QiblatPageState extends State<QiblatPage> {
  double? _heading;
  double _qiblatDirection = 295.0;

  /// Lokasi pengguna (dipakai agar arah kiblat sesuai lokasi jadwal shalat).
  double _latitude = -6.2088;
  double _longitude = 106.8456;
  String _locationName = 'Jakarta';

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _latitude = prefs.getDouble('prayer_lat') ?? _latitude;
      _longitude = prefs.getDouble('prayer_lng') ?? _longitude;
      _locationName = prefs.getString('prayer_location') ?? _locationName;
    });
    _calculateQiblat();
  }

  void _calculateQiblat() {
    final lat1 = _latitude * math.pi / 180;
    final lon1 = _longitude * math.pi / 180;
    const lat2 = 21.4225 * math.pi / 180;
    const lon2 = 39.8262 * math.pi / 180;

    final dLon = lon2 - lon1;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final bearing = math.atan2(y, x) * 180 / math.pi;
    final qiblat = (bearing + 360) % 360;

    setState(() => _qiblatDirection = qiblat);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackgroundColor(context),
      body: Column(
        children: [
          const AppPageHeader(
            icon: Icons.explore_rounded,
            iconAsset: AppIconAssets.arahKiblat,
            title: 'Arah Kiblat',
            subtitle: Text('Sesuaikan dengan lokasi jadwal shalatmu'),
          ),
          Expanded(
            child: StreamBuilder<CompassEvent>(
              stream: FlutterCompass.events,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildError('Sensor kompas tidak tersedia');
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                // `heading` sengaja nullable: paket flutter_compass mengirim
                // null di perangkat tanpa sensor magnetometer (dokumentasinya
                // eksplisit). `snapshot.hasData` tidak menjamin heading terisi,
                // jadi `!` di sini akan melempar TypeError.
                final heading = snapshot.data!.heading;
                if (heading == null) {
                  return _buildError('Sensor kompas tidak tersedia');
                }
                _heading = heading;

                // Dial-nya diam (label N/E/S/W tidak ikut berputar), sehingga
                // badge Kiblat harus digambar pada sudut dunia yang sebenarnya.
                // Rumus "heading - qiblat" hanya sah kalau seluruh dial ikut
                // berotasi sebesar -heading, dan `%` di Dart mengikuti tanda
                // dividend sehingga bisa negatif. Caret sebelum wajib, kalau
                // tidak jarum bisa terbalik 360 derajat saat menghadap utara.
                final qiblatOnDial = (_qiblatDirection - heading + 360) % 360;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    AppSpacing.bottomContent,
                  ),
                  children: [
                    Center(child: _buildCompass(context, qiblatOnDial)),
                    const SizedBox(height: 20),
                    _buildInfoCard(context),
                    const SizedBox(height: 12),
                    _buildNoteCard(context),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildCompass(BuildContext context, double qiblatOnDial) {
    final dial = math.min(300.0, MediaQuery.sizeOf(context).width - 64);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = accentColorOnSurface(context);

    // Ikon Ka'bah diletakkan di tepi kompas mengikuti arah kiblat, bukan di
    // tengah. Alignment memakai koordinat -1..1 relatif terhadap setengah
    // ukuran kompas, jadi 0,78 menjaga ikon tetap di dalam garis luar.
    final rad = qiblatOnDial * math.pi / 180;
    const jarakTepi = 0.78;
    final penempatanKabah = Alignment(
      math.sin(rad) * jarakTepi,
      -math.cos(rad) * jarakTepi,
    );

    return Container(
      width: dial,
      height: dial,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.primary.withValues(alpha: isDark ? 0.20 : 0.10),
            Colors.transparent,
          ],
        ),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: isDark ? 0.50 : 0.30),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.10),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Degree markers.
          ...List.generate(36, (i) {
            final angle = i * 10.0;
            final isMain = i % 9 == 0;
            return Transform.rotate(
              angle: angle * math.pi / 180,
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: isMain ? 3 : 1,
                  height: isMain ? 20 : 10,
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: isMain ? primary : mutedTextColor(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            );
          }),
          _buildDirectionLabel('N', 0),
          _buildDirectionLabel('E', 90),
          _buildDirectionLabel('S', 180),
          _buildDirectionLabel('W', 270),
          // Penanda kiblat di tepi dial, ikon tetap tegak.
          Align(
            alignment: penempatanKabah,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.45),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    AppIconAssets.kabah,
                    width: 38,
                    height: 38,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Text(
                    'KIBLAT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Center dot.
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

    return ModernCard(
      radius: 22,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AppIconAssets.kabah,
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 10),
              Text(
                '${_qiblatDirection.toStringAsFixed(1)}°',
                style: TextStyle(
                  fontSize: 30,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: accentColorOnSurface(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Dari Utara, searah jarum jam',
            style: TextStyle(
              fontSize: 12,
              color: mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.07),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color:
                    AppColors.primary.withValues(alpha: isDark ? 0.26 : 0.12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 14,
                  color: accentColorOnSurface(context),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Lokasi: $_locationName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.50),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.gps_fixed_rounded, size: 17, color: gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Arah Anda sekarang: '
                  '${_heading == null ? '—' : '${_heading!.toStringAsFixed(1)}°'}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: mutedTextColor(context),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AppColors.goldLight : AppColors.goldTua;

    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: isDark ? 0.12 : 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: isDark ? 0.28 : 0.22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Pastikan HP tidak dekat dengan benda magnetik agar arah '
              'kompas lebih akurat. Jika arah terasa melenceng, gerakkan HP '
              'membentuk angka delapan beberapa kali.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionLabel(String label, double angle) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.explore_off_rounded,
              size: 48,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: mutedTextColor(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Arah kiblat dari $_locationName: '
            '${_qiblatDirection.toStringAsFixed(1)}°',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          if (_heading != null)
            Text(
              'Arah Anda sekarang: ${_heading!.toStringAsFixed(1)}°',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
        ],
      );
}
