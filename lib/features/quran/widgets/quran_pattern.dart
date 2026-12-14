import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ornamen geometris tipis untuk header Al-Qur'an.
///
/// Motifnya sengaja abstrak (busur, lingkaran, dan bintang delapan sudut),
/// bukan siluet masjid. Tujuannya memberi tekstur pada bidang gradien tanpa
/// bersaing dengan teks Arab dan judul yang ada di atasnya.
class QuranPattern extends StatelessWidget {
  const QuranPattern({
    super.key,
    this.opacity = 0.16,
    this.color = Colors.white,
    this.accent = const Color(0xFFD4AF37),
  });

  final double opacity;
  final Color color;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _QuranPatternPainter(
          opacity: opacity,
          color: color,
          accent: accent,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _QuranPatternPainter extends CustomPainter {
  _QuranPatternPainter({
    required this.opacity,
    required this.color,
    required this.accent,
  });

  final double opacity;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color.withValues(alpha: opacity);

    final aksen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withValues(alpha: (opacity * 0.9).clamp(0.0, 0.4));

    final isi = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: (opacity * 0.2).clamp(0.0, 0.12));

    // Busur besar di sudut kanan atas, seperti mihrab yang terpotong layar.
    final pusat = Offset(size.width * 1.02, -size.height * 0.12);
    for (final skala in const [0.92, 0.72, 0.52]) {
      canvas.drawCircle(
        pusat,
        size.width * skala * 0.55,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = color.withValues(alpha: opacity * 0.55),
      );
    }

    // Lengkung tipis di kiri bawah supaya komposisi tidak berat sebelah.
    final lengkung = Path()
      ..moveTo(-size.width * 0.05, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.44,
        size.width * 0.5,
        size.height * 0.78,
      );
    canvas.drawPath(
      lengkung,
      garis..strokeWidth = 1.2,
    );

    // Bintang delapan sudut: dua persegi yang ditumpuk dengan rotasi 45°.
    _bintang(canvas, size, isi, aksen);
  }

  void _bintang(Canvas canvas, Size size, Paint isi, Paint aksen) {
    final pusat = Offset(size.width * 0.12, size.height * 0.3);
    final r = (size.shortestSide * 0.13).clamp(14.0, 42.0);

    for (final rotasi in const [0.0, math.pi / 4]) {
      final persegi = Path();
      for (var i = 0; i < 4; i++) {
        final sudut = rotasi + (math.pi / 2) * i;
        final titik = Offset(
          pusat.dx + math.cos(sudut) * r,
          pusat.dy + math.sin(sudut) * r,
        );
        if (i == 0) {
          persegi.moveTo(titik.dx, titik.dy);
        } else {
          persegi.lineTo(titik.dx, titik.dy);
        }
      }
      persegi.close();
      canvas.drawPath(persegi, isi);
      canvas.drawPath(persegi, aksen..strokeWidth = 1.2);
    }
  }

  @override
  bool shouldRepaint(_QuranPatternPainter lama) =>
      lama.opacity != opacity || lama.color != color || lama.accent != accent;
}
