import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';

// Paints the Ramadan card in the app's deep green: stars, a crescent, and three glowing lanterns hanging on the end side.
class RamadanLanternsPainter extends CustomPainter {
  final TextDirection textDirection;

  // Creates the painter; the lanterns hang on the end side so the text stays clear.
  const RamadanLanternsPainter({required this.textDirection});

  // Draws the sky, the stars, the crescent and the lanterns from back to front.
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColorsManager.primaryMiddle, ColorsManager.brandDeep],
        ).createShader(rect),
    );
    paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.06), cell: 40);
    _paintStars(canvas, size);
    final rtl = textDirection == TextDirection.rtl;
    double x(double fraction) => rtl ? size.width * fraction : size.width * (1 - fraction);
    final unit = math.min(size.width * 0.05, size.height * 0.11);
    _paintCrescent(canvas, Offset(x(0.42), size.height * 0.2), unit * 0.75);
    _paintLantern(canvas, Offset(x(0.09), 0), size.height * 0.16, unit * 0.9);
    _paintLantern(canvas, Offset(x(0.2), 0), size.height * 0.36, unit * 1.15);
    _paintLantern(canvas, Offset(x(0.31), 0), size.height * 0.08, unit * 0.8);
  }

  // Scatters small stars, always in the same places.
  void _paintStars(Canvas canvas, Size size) {
    final random = math.Random(17);
    final paint = Paint();
    for (var i = 0; i < 26; i++) {
      paint.color = ColorsManager.starLight.withValues(alpha: 0.25 + random.nextDouble() * 0.5);
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height * 0.85),
        0.6 + random.nextDouble() * 0.9,
        paint,
      );
    }
  }

  // Draws a gold crescent with a soft halo by cutting a shifted circle out of a full one.
  void _paintCrescent(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(
      c,
      r * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.18), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 2.6)),
    );
    canvas.saveLayer(Rect.fromCircle(center: c, radius: r * 1.3), Paint());
    canvas.drawCircle(c, r, Paint()..color = ColorsManager.windowLight);
    canvas.drawCircle(c + Offset(r * 0.45, -r * 0.2), r * 0.85, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  // Draws a Ramadan lantern on a chain: a ring and domed cap, a body of lit glass panes with gold frames, and a pointed base.
  void _paintLantern(Canvas canvas, Offset top, double chain, double w) {
    final gold = Paint()..color = ColorsManager.secondry;
    final frame = Paint()
      ..color = ColorsManager.secondryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(
        top,
        top + Offset(0, chain),
        Paint()
          ..color = ColorsManager.secondry.withValues(alpha: 0.7)
          ..strokeWidth = 0.9);
    final x = top.dx;
    final ringY = top.dy + chain;
    canvas.drawCircle(Offset(x, ringY + w * 0.12), w * 0.12, frame..color = ColorsManager.secondry);
    final capTop = ringY + w * 0.24;
    final capBottom = capTop + w * 0.5;
    canvas.drawPath(
      Path()
        ..moveTo(x - w * 0.55, capBottom)
        ..quadraticBezierTo(x - w * 0.5, capTop, x, capTop)
        ..quadraticBezierTo(x + w * 0.5, capTop, x + w * 0.55, capBottom)
        ..close(),
      gold,
    );
    final bodyTop = capBottom;
    final bodyBottom = bodyTop + w * 1.35;
    final mid = Offset(x, (bodyTop + bodyBottom) / 2);
    canvas.drawCircle(
      mid,
      w * 2.2,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.32), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: mid, radius: w * 2.2)),
    );
    final body = Path()
      ..moveTo(x - w * 0.55, bodyTop)
      ..lineTo(x + w * 0.55, bodyTop)
      ..lineTo(x + w * 0.72, bodyTop + w * 0.45)
      ..lineTo(x + w * 0.5, bodyBottom)
      ..lineTo(x - w * 0.5, bodyBottom)
      ..lineTo(x - w * 0.72, bodyTop + w * 0.45)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColorsManager.starLight, ColorsManager.windowLight, ColorsManager.dawnGlow],
        ).createShader(Rect.fromLTRB(x - w, bodyTop, x + w, bodyBottom)),
    );
    final lines = Paint()
      ..color = ColorsManager.secondryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawPath(body, lines);
    canvas.drawLine(Offset(x - w * 0.72, bodyTop + w * 0.45), Offset(x + w * 0.72, bodyTop + w * 0.45), lines);
    for (final dx in [-0.22, 0.22]) {
      canvas.drawLine(Offset(x + w * dx, bodyTop), Offset(x + w * dx * 0.9, bodyBottom), lines);
    }
    canvas.drawPath(
      Path()
        ..moveTo(x - w * 0.5, bodyBottom)
        ..lineTo(x + w * 0.5, bodyBottom)
        ..lineTo(x, bodyBottom + w * 0.55)
        ..close(),
      gold,
    );
    canvas.drawCircle(Offset(x, bodyBottom + w * 0.62), w * 0.08, gold);
  }

  // Repaints only when the direction changes.
  @override
  bool shouldRepaint(covariant RamadanLanternsPainter oldDelegate) => oldDelegate.textDirection != textDirection;
}
