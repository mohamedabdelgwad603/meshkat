import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Paints the gold line-art motif of an adhkar card on its flat panel: a rising sun for morning, a crescent for evening, a crescent and stars for sleep.
class AdhkarScenePainter extends CustomPainter {
  final AdhkarKind kind;
  final TextDirection textDirection;

  // Creates the painter; the motif sits on the end side so it never sits under the icon.
  const AdhkarScenePainter({required this.kind, required this.textDirection});

  // Draws the motif for the kind and a faint arabesque along the bottom.
  @override
  void paint(Canvas canvas, Size size) {
    final rtl = textDirection == TextDirection.rtl;
    final endX = rtl ? size.width * 0.22 : size.width * 0.78;
    const gold = ColorsManager.secondry;
    if (kind == AdhkarKind.sleep) {
      canvas.drawRect(Offset.zero & size, Paint()..color = ColorsManager.nightSky);
    }
    switch (kind) {
      case AdhkarKind.morning:
        _paintSun(canvas, Offset(endX, size.height * 0.3), size.width * 0.07, gold);
      case AdhkarKind.evening:
        _paintCrescent(canvas, Offset(endX, size.height * 0.32), size.width * 0.09, gold);
      case AdhkarKind.sleep:
        _paintCrescent(canvas, Offset(endX, size.height * 0.32), size.width * 0.09, gold);
        _paintStars(canvas, size, endX);
    }
  }

  // Draws a sun as a ring with a dot and alternating long and short rays.
  void _paintSun(Canvas canvas, Offset c, double r, Color color) {
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, line);
    canvas.drawCircle(c, r * 0.28, Paint()..color = color);
    for (var i = 0; i < 16; i++) {
      final a = 2 * math.pi * i / 16;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * r * 1.3, c + dir * r * (i.isEven ? 1.85 : 1.55), line);
    }
  }

  // Draws a solid gold crescent by cutting a shifted circle out of a full one.
  void _paintCrescent(Canvas canvas, Offset c, double r, Color color) {
    canvas.saveLayer(Rect.fromCircle(center: c, radius: r * 1.3), Paint());
    canvas.drawCircle(c, r, Paint()..color = color);
    canvas.drawCircle(c + Offset(r * 0.45, -r * 0.2), r * 0.85, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  // Places a few small four-point stars around the crescent, always in the same spots.
  void _paintStars(Canvas canvas, Size size, double endX) {
    final paint = Paint()..color = ColorsManager.secondry.withValues(alpha: 0.8);
    for (final (dx, dy, r) in [(0.16, 0.12, 3.2), (-0.12, 0.5, 2.4), (0.2, 0.62, 2.0), (-0.2, 0.18, 1.8)]) {
      final c = Offset(endX + dx * size.width, dy * size.height);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r),
        paint,
      );
    }
  }

  // Repaints only when the kind or direction changes.
  @override
  bool shouldRepaint(covariant AdhkarScenePainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.textDirection != textDirection;
}
