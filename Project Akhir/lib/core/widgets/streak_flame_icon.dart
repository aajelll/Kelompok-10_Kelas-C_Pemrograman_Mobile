import 'package:flutter/material.dart';

import '../../features/streak/providers/streak_provider.dart';

/// Ikon api berkarakter (memiliki mata dan mulut) dengan warna per level streak.
class StreakFlameIcon extends StatelessWidget {
  const StreakFlameIcon({
    super.key,
    required this.level,
    this.alive = true,
    this.size = 32,
  });

  final StreakLevel level;
  final bool alive;
  final double size;

  static Color colorFor(StreakLevel level, {bool alive = true}) {
    if (!alive) return const Color(0xFF9CA3AF);
    switch (level) {
      case StreakLevel.yellow:
        return const Color(0xFFFACC15);
      case StreakLevel.orange:
        return const Color(0xFFF97316);
      case StreakLevel.red:
        return const Color(0xFFEF4444);
      case StreakLevel.purple:
        return const Color(0xFF9333EA);
    }
  }

  static Color _innerColorFor(StreakLevel level, bool alive) {
    if (!alive) return const Color(0xFFD1D5DB);
    switch (level) {
      case StreakLevel.yellow:
        return const Color(0xFFFEF08A);
      case StreakLevel.orange:
        return const Color(0xFFFDBA74);
      case StreakLevel.red:
        return const Color(0xFFFCA5A5);
      case StreakLevel.purple:
        return const Color(0xFFD8B4FE);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FlamePainter(
          outerColor: colorFor(level, alive: alive),
          innerColor: _innerColorFor(level, alive),
          alive: alive,
        ),
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter({
    required this.outerColor,
    required this.innerColor,
    required this.alive,
  });

  final Color outerColor;
  final Color innerColor;
  final bool alive;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bentuk api utama
    final outer = Path()
      ..moveTo(w * 0.50, h * 0.04)
      ..cubicTo(w * 0.66, h * 0.22, w * 0.86, h * 0.40, w * 0.86, h * 0.63)
      ..cubicTo(w * 0.86, h * 0.84, w * 0.70, h * 0.96, w * 0.50, h * 0.96)
      ..cubicTo(w * 0.30, h * 0.96, w * 0.14, h * 0.84, w * 0.14, h * 0.63)
      ..cubicTo(w * 0.14, h * 0.46, w * 0.24, h * 0.34, w * 0.32, h * 0.26)
      ..cubicTo(w * 0.31, h * 0.36, w * 0.37, h * 0.41, w * 0.40, h * 0.36)
      ..cubicTo(w * 0.40, h * 0.23, w * 0.44, h * 0.13, w * 0.50, h * 0.04)
      ..close();

    canvas.drawPath(outer, Paint()..color = outerColor);

    // Bagian dalam api
    final inner = Path()
      ..moveTo(w * 0.50, h * 0.34)
      ..cubicTo(w * 0.63, h * 0.46, w * 0.72, h * 0.57, w * 0.72, h * 0.71)
      ..cubicTo(w * 0.72, h * 0.84, w * 0.62, h * 0.92, w * 0.50, h * 0.92)
      ..cubicTo(w * 0.38, h * 0.92, w * 0.28, h * 0.84, w * 0.28, h * 0.71)
      ..cubicTo(w * 0.28, h * 0.57, w * 0.38, h * 0.46, w * 0.50, h * 0.34)
      ..close();

    canvas.drawPath(inner, Paint()..color = innerColor);

    // Wajah lucu (mata & mulut)
    final facePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.fill;
    final eyeRadius = w * 0.055;
    final leftEye = Offset(w * 0.39, h * 0.63);
    final rightEye = Offset(w * 0.61, h * 0.63);

    canvas.drawCircle(leftEye, eyeRadius, facePaint);
    canvas.drawCircle(rightEye, eyeRadius, facePaint);

    // Kilau mata
    final glintPaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(w * 0.375, h * 0.615),
      eyeRadius * 0.38,
      glintPaint,
    );
    canvas.drawCircle(
      Offset(w * 0.595, h * 0.615),
      eyeRadius * 0.38,
      glintPaint,
    );

    // Pipi merah muda saat aktif
    if (alive) {
      final blushPaint = Paint()..color = const Color(0x44FF4D6D);
      canvas.drawCircle(Offset(w * 0.32, h * 0.70), w * 0.045, blushPaint);
      canvas.drawCircle(Offset(w * 0.68, h * 0.70), w * 0.045, blushPaint);
    }

    // Mulut
    final mouthPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.045).clamp(1.2, 3.5)
      ..strokeCap = StrokeCap.round;

    final mouth = Path();
    if (alive) {
      mouth.moveTo(w * 0.42, h * 0.72);
      mouth.quadraticBezierTo(w * 0.50, h * 0.80, w * 0.58, h * 0.72);
    } else {
      mouth.moveTo(w * 0.43, h * 0.74);
      mouth.lineTo(w * 0.57, h * 0.74);
    }
    canvas.drawPath(mouth, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant _FlamePainter old) =>
      old.outerColor != outerColor ||
      old.innerColor != innerColor ||
      old.alive != alive;
}
