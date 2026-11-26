import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';

// Paints the moon as it looks on the given day of the Hijri month: a thin crescent at the start, full in the middle, waning at the end.
class MoonPhasePainter extends CustomPainter {
  final int hijriDay;

  // Creates the painter for the given Hijri day.
  const MoonPhasePainter({required this.hijriDay});

  // Draws a soft halo, the dim disk and the lit part bounded by the terminator.
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.62;
    final halo = Rect.fromCircle(center: center, radius: r * 1.6);
    canvas.drawCircle(
      center,
      r * 1.6,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.28), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(halo),
    );
    canvas.drawCircle(center, r, Paint()..color = ColorsManager.starLight.withValues(alpha: 0.1));
    final phase = (hijriDay / 29.53).clamp(0.0, 0.999);
    final k = math.cos(2 * math.pi * phase);
    final disk = Rect.fromCircle(center: center, radius: r);
    final lit = Path()
      ..moveTo(center.dx, center.dy - r)
      ..arcTo(disk, -math.pi / 2, math.pi, false)
      ..arcTo(Rect.fromCenter(center: center, width: 2 * r * k.abs(), height: 2 * r), math.pi / 2,
          k > 0 ? -math.pi : math.pi, false)
      ..close();
    canvas.save();
    if (phase > 0.5) {
      canvas.translate(center.dx * 2, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawPath(
      lit,
      Paint()
        ..shader =
            const RadialGradient(colors: [ColorsManager.starLight, ColorsManager.windowLight]).createShader(disk),
    );
    canvas.restore();
  }

  // Repaints only when the day changes.
  @override
  bool shouldRepaint(covariant MoonPhasePainter oldDelegate) => oldDelegate.hijriDay != hijriDay;
}
