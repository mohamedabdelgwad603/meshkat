import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';

// Paints the night sky behind the today's-date cards: deep green, a faint star lattice, scattered stars and a gold glow.
class CalendarScenePainter extends CustomPainter {
  // Creates the painter.
  const CalendarScenePainter();

  // Draws the gradient, glow, lattice and stars.
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorsManager.nightSky, ColorsManager.primaryMiddle, ColorsManager.brandDeep],
        ).createShader(rect),
    );
    final glow = Offset(size.width * 0.5, size.height * 1.1);
    canvas.drawCircle(
      glow,
      size.width * 0.7,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.18), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: glow, radius: size.width * 0.7)),
    );
    paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.07), cell: 44);
    final random = math.Random(5);
    final star = Paint();
    for (var i = 0; i < 22; i++) {
      star.color = ColorsManager.starLight.withValues(alpha: 0.25 + random.nextDouble() * 0.5);
      canvas.drawCircle(Offset(random.nextDouble() * size.width, random.nextDouble() * size.height * 0.8),
          0.6 + random.nextDouble() * 0.9, star);
    }
  }

  // The scene never changes.
  @override
  bool shouldRepaint(covariant CalendarScenePainter oldDelegate) => false;
}
