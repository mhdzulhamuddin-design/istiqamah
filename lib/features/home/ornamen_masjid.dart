import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ornamen latar bergaya masjid modern, digambar sebagai vektor.
class OrnamenMasjid extends StatelessWidget {
  const OrnamenMasjid({
    super.key,
    this.opacity = 0.15,
    this.color = Colors.white,
    this.emas = const Color(0xFFD4AF37),
  });

  final double opacity;
  final Color color;
  final Color emas;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _MasjidPainter(opacity: opacity, color: color, emas: emas),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _MasjidPainter extends CustomPainter {
  _MasjidPainter(
      {required this.opacity, required this.color, required this.emas});

  final double opacity;
  final Color color;
  final Color emas;

  static const double _badanKiri = 0.235;
  static const double _badanKanan = 0.765;
  static const double _badanAtap = 0.585;
  static const double _dasar = 0.935;

  static const double _menara = 0.115;
  static const double _menaraLebar = 0.019;
  static const double _menaraAtas = 0.335;

  static const double _kubah = 0.5;
  static const double _kubahLebar = 0.128;
  static const double _kubahAtas = 0.295;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    double dx(double v) => v * size.width;
    double dy(double v) => v * size.height;
    Offset at(double fx, double fy) => Offset(dx(fx), dy(fy));

    final tebal = size.shortestSide * 0.005;
    final siluet = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal.clamp(0.9, 2.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final aksen = Paint()
      ..color = emas.withValues(alpha: (opacity * 2.4).clamp(0.0, 0.62))
      ..style = PaintingStyle.stroke
      ..strokeWidth = (tebal * 1.25).clamp(1.1, 2.8)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final isi = Paint()
      ..color = color.withValues(alpha: opacity * 0.32)
      ..style = PaintingStyle.fill;

    canvas.drawLine(
      at(0.06, _dasar),
      at(0.94, _dasar),
      Paint()
        ..color = color.withValues(alpha: opacity * 0.5)
        ..strokeWidth = tebal.clamp(0.6, 1.4),
    );

    final badan = Path()
      ..moveTo(dx(_badanKiri), dy(_dasar))
      ..lineTo(dx(_badanKiri), dy(_badanAtap))
      ..quadraticBezierTo(
        dx(0.345),
        dy(_badanAtap - 0.042),
        dx(0.425),
        dy(_badanAtap + 0.012),
      )
      ..quadraticBezierTo(
        dx(0.575),
        dy(_badanAtap - 0.042),
        dx(0.655),
        dy(_badanAtap + 0.012),
      )
      ..lineTo(dx(_badanKanan), dy(_badanAtap))
      ..lineTo(dx(_badanKanan), dy(_dasar))
      ..close();
    canvas.drawPath(badan, isi);
    canvas.drawPath(badan, siluet);

    final bawahKubah = dy(_badanAtap + 0.02);
    final kubah = Path()
      ..moveTo(dx(_kubah - _kubahLebar), bawahKubah)
      ..cubicTo(
        dx(_kubah - _kubahLebar),
        dy(_kubahAtas + 0.11),
        dx(_kubah - _kubahLebar * 0.62),
        dy(_kubahAtas + 0.028),
        dx(_kubah),
        dy(_kubahAtas),
      )
      ..cubicTo(
        dx(_kubah + _kubahLebar * 0.62),
        dy(_kubahAtas + 0.028),
        dx(_kubah + _kubahLebar),
        dy(_kubahAtas + 0.11),
        dx(_kubah + _kubahLebar),
        bawahKubah,
      );
    canvas.drawPath(kubah, siluet);

    _bulanSabit(canvas, at(_kubah, _kubahAtas - 0.012), size, aksen);

    for (final cx in const [_menara, 1 - _menara]) {
      final kiri = dx(cx - _menaraLebar);
      final kanan = dx(cx + _menaraLebar);

      final menara = Path()
        ..moveTo(kiri, dy(_dasar))
        ..lineTo(kiri, dy(_menaraAtas + 0.03))
        ..lineTo(kanan, dy(_menaraAtas + 0.03))
        ..lineTo(kanan, dy(_dasar))
        ..close();
      canvas.drawPath(menara, isi);
      canvas.drawPath(menara, siluet);

      for (final tinggi in const [0.44, 0.52]) {
        canvas.drawLine(
          Offset(kiri, dy(tinggi)),
          Offset(kanan, dy(tinggi)),
          aksen,
        );
      }

      canvas.drawArc(
        Rect.fromLTRB(
          kiri,
          dy(_menaraAtas - 0.045),
          kanan,
          dy(_menaraAtas + 0.035),
        ),
        3.14159,
        3.14159,
        false,
        siluet,
      );
      canvas.drawLine(
        at(cx, _menaraAtas - 0.045),
        at(cx, _menaraAtas - 0.115),
        aksen,
      );
    }

    final pintuKiri = dx(_kubah - 0.042);
    final pintuKanan = dx(_kubah + 0.042);
    final puncakPintu = dy(0.685);
    final sisiPintu = Path()
      ..moveTo(pintuKiri, dy(_dasar))
      ..lineTo(pintuKiri, puncakPintu)
      ..lineTo(dx(_kubah), dy(0.645))
      ..lineTo(pintuKanan, puncakPintu)
      ..lineTo(pintuKanan, dy(_dasar));
    canvas.drawPath(sisiPintu, aksen);
  }

  void _bulanSabit(Canvas canvas, Offset pusat, Size size, Paint emas) {
    final r = (size.shortestSide * 0.042).clamp(4.0, 16.0);
    final dalam = pusat.translate(r * 0.46, -r * 0.30);
    final ri = r * 0.94;

    final d = (dalam - pusat).distance;
    if (d >= r + ri || d <= (r - ri).abs()) return;

    final a = (d * d + r * r - ri * ri) / (2 * d);
    final h = math.sqrt(math.max(0, r * r - a * a));
    if (h <= 0) return;

    final ux = (dalam.dx - pusat.dx) / d;
    final uy = (dalam.dy - pusat.dy) / d;
    final titik = Offset(pusat.dx + a * ux, pusat.dy + a * uy);
    final atas = Offset(titik.dx - h * uy, titik.dy + h * ux);
    final bawah = Offset(titik.dx + h * uy, titik.dy - h * ux);

    canvas.drawArc(
      Rect.fromCircle(center: pusat, radius: r),
      _sudut(pusat, atas),
      _sudutRentang(pusat, atas, bawah),
      false,
      emas,
    );
    canvas.drawArc(
      Rect.fromCircle(center: dalam, radius: ri),
      _sudut(dalam, bawah),
      _sudutRentang(dalam, bawah, atas),
      false,
      emas,
    );
  }

  static double _sudut(Offset pusat, Offset titik) =>
      math.atan2(titik.dy - pusat.dy, titik.dx - pusat.dx);

  static double _sudutRentang(Offset pusat, Offset dari, Offset ke) {
    var selisih = _sudut(pusat, ke) - _sudut(pusat, dari);
    while (selisih <= 0) {
      selisih += 2 * math.pi;
    }
    return selisih;
  }

  @override
  bool shouldRepaint(_MasjidPainter lama) =>
      lama.opacity != opacity || lama.color != color || lama.emas != emas;
}
