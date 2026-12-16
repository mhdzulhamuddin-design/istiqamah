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
    final dial = math.min(320.0, MediaQuery.sizeOf(context).width - 48);
    final gold = Theme.of(context).brightness == Brightness.dark
        ? AppColors.goldLight
        : AppColors.goldTua;
    final heading = _heading ?? 0;

    Widget titik(String label, Alignment pos) => Align(
          alignment: pos,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: gold,
            ),
          ),
        );

    return SizedBox(
      width: dial,
      height: dial,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(dial),
            painter: _QiblaCompassPainter(qiblatOnDial, gold),
          ),
          titik('N', const Alignment(0, -0.60)),
          titik('E', const Alignment(0.60, 0)),
          titik('S', const Alignment(0, 0.60)),
          titik('W', const Alignment(-0.60, 0)),
          // Ka'bah di puncak kompas, mengikuti referensi.
          Align(
            alignment: const Alignment(0, -0.90),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: gold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: gold.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    AppIconAssets.kabah,
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'QIBLA',
                  style: TextStyle(
                    color: gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.84),
            child: Text(
              'KIBLAT ${heading.toStringAsFixed(0)}°  '
              '${_qiblatDirection.toStringAsFixed(0)}° QIBLA',
              style: TextStyle(
                color: gold,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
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


/// Pelukis kompas kiblat: cincin emas, pola geometris, garis derajat,
/// jarum emas yang menunjuk kiblat, dan ornamen tengah.
class _QiblaCompassPainter extends CustomPainter {
  const _QiblaCompassPainter(this.qiblatOnDial, this.gold);

  final double qiblatOnDial;
  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    final hijauTua = const Color(0xFF0C352B);
    final hijauMuda = const Color(0xFF176B56);

    // Bidang kompas dengan gradasi radial.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [hijauMuda, hijauTua],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // Dua cincin emas.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = gold
        ..strokeWidth = 5,
    );
    canvas.drawCircle(
      c,
      r - 9,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = gold.withValues(alpha: 0.55)
        ..strokeWidth = 1.4,
    );

    // Pola geometris di cincin luar.
    final pola = Paint()
      ..style = PaintingStyle.stroke
      ..color = gold.withValues(alpha: 0.24)
      ..strokeWidth = 1.2;
    for (var i = 0; i < 72; i++) {
      final a = i * math.pi / 36;
      final p1 = c + Offset(math.cos(a) * (r - 14), math.sin(a) * (r - 14));
      final p2 = c + Offset(math.cos(a) * (r - 34), math.sin(a) * (r - 34));
      canvas.drawLine(p1, p2, pola);
      if (i % 6 == 0) {
        final p3 =
            c + Offset(math.cos(a + 0.035) * (r - 24), math.sin(a + 0.035) * (r - 24));
        final p4 =
            c + Offset(math.cos(a - 0.035) * (r - 24), math.sin(a - 0.035) * (r - 24));
        canvas.drawLine(p3, p2, pola);
        canvas.drawLine(p4, p2, pola);
      }
    }

    // Garis derajat utama.
    final garis = Paint()
      ..color = gold.withValues(alpha: 0.8)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18 - math.pi / 2;
      final panjang = i % 9 == 0 ? 18.0 : 9.0;
      final p1 = c + Offset(math.cos(a) * (r - 38), math.sin(a) * (r - 38));
      final p2 =
          c + Offset(math.cos(a) * (r - 38 - panjang), math.sin(a) * (r - 38 - panjang));
      canvas.drawLine(p1, p2, garis);
    }

    // Lingkaran dalam.
    canvas.drawCircle(
      c,
      r * 0.64,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = gold.withValues(alpha: 0.45)
        ..strokeWidth = 1.4,
    );

    // Jarum emas menunjuk arah kiblat pada dial.
    final a = qiblatOnDial * math.pi / 180 - math.pi / 2;
    final dx = math.cos(a);
    final dy = math.sin(a);
    final panjang = r * 0.54;
    final lebar = r * 0.055;
    final ujung = c + Offset(dx * panjang, dy * panjang);
    final ekor = c - Offset(dx * panjang * 0.82, dy * panjang * 0.82);
    final samping1 = c + Offset(-dy * lebar, dx * lebar);
    final samping2 = c - Offset(-dy * lebar, dx * lebar);

    final jarum = Path()
      ..moveTo(ujung.dx, ujung.dy)
      ..lineTo(samping1.dx, samping1.dy)
      ..lineTo(ekor.dx, ekor.dy)
      ..lineTo(samping2.dx, samping2.dy)
      ..close();
    canvas.drawPath(
      jarum,
      Paint()
        ..shader = LinearGradient(
          colors: [gold, gold.withValues(alpha: 0.55)],
        ).createShader(Rect.fromCircle(center: c, radius: panjang)),
    );

    // Ornamen tengah.
    canvas.drawCircle(c, 20, Paint()..color = gold);
    canvas.drawCircle(c, 13, Paint()..color = hijauTua);
    final hias = Paint()
      ..color = gold
      ..strokeWidth = 1.5;
    for (var i = 0; i < 8; i++) {
      final ang = i * math.pi / 4;
      canvas.drawLine(
        c,
        c + Offset(math.cos(ang) * 11, math.sin(ang) * 11),
        hias,
      );
    }
    canvas.drawCircle(c, 4, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter old) =>
      old.qiblatOnDial != qiblatOnDial;
}
