import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';

// Paints the timeless recitations backdrop: deep green, a faint star lattice, and a gold old radio microphone with sound waves.
class VintageMicrophonePainter extends CustomPainter {
  final TextDirection textDirection;

  // Creates the painter; the microphone stands on the end side so the text stays clear.
  const VintageMicrophonePainter({required this.textDirection});

  // Draws the background, then the microphone and its waves.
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
    final rtl = textDirection == TextDirection.rtl;
    final unit = math.min(size.height * 0.2, size.width * 0.09);
    final center = Offset(rtl ? size.width * 0.17 : size.width * 0.83, size.height * 0.44);
    canvas.drawCircle(
      center,
      unit * 2.8,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.2), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: unit * 2.8)),
    );
    _paintWaves(canvas, center, unit);
    _paintMicrophone(canvas, center, unit);
  }

  // Draws three arcs on each side of the microphone, fading outwards.
  void _paintWaves(Canvas canvas, Offset c, double u) {
    for (var i = 0; i < 3; i++) {
      final paint = Paint()
        ..color = ColorsManager.secondry.withValues(alpha: 0.55 - i * 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;
      final r = u * (1.25 + i * 0.42);
      final box = Rect.fromCircle(center: c, radius: r);
      canvas.drawArc(box, -0.6, 1.2, false, paint);
      canvas.drawArc(box, math.pi - 0.6, 1.2, false, paint);
    }
  }

  // Draws a capsule microphone head with grille lines, its ring mount and a short stand.
  void _paintMicrophone(Canvas canvas, Offset c, double u) {
    final gold = Paint()..color = ColorsManager.secondry;
    final line = Paint()
      ..color = ColorsManager.secondryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final head =
        RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: u * 1.1, height: u * 1.6), Radius.circular(u * 0.55));
    canvas.drawRRect(head, Paint()..color = ColorsManager.windowLight);
    canvas.save();
    canvas.clipRRect(head);
    for (var y = head.top + u * 0.18; y < head.bottom; y += u * 0.2) {
      canvas.drawLine(Offset(head.left, y), Offset(head.right, y), line);
    }
    canvas.restore();
    canvas.drawRRect(head, line..strokeWidth = 1.4);
    canvas.drawRect(Rect.fromCenter(center: c, width: u * 1.25, height: u * 0.16), gold);
    final ring = Paint()
      ..color = ColorsManager.secondry
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawArc(Rect.fromCenter(center: c, width: u * 1.6, height: u * 2.1), 0.15, math.pi - 0.3, false, ring);
    final foot = c + Offset(0, u * 1.05);
    canvas.drawLine(foot, foot + Offset(0, u * 0.5), ring);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: foot + Offset(0, u * 0.56), width: u * 1.1, height: u * 0.14),
          Radius.circular(u * 0.07)),
      gold,
    );
  }

  // Repaints only when the direction changes.
  @override
  bool shouldRepaint(covariant VintageMicrophonePainter oldDelegate) => oldDelegate.textDirection != textDirection;
}
