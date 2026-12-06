import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/islamic_star_painter.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';

// Paints the similar-phrases home card: deep green with a star lattice and two overlapping gold stars, like two matching verses.
class MutashabihatCardPainter extends CustomPainter {
  final TextDirection textDirection;

  // Creates the painter; the stars sit on the end side, away from the text.
  const MutashabihatCardPainter({required this.textDirection});

  // Draws the gradient, glow, lattice and the twin stars.
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColorsManager.brandDeep, ColorsManager.primaryMiddle],
        ).createShader(rect),
    );
    final endX = textDirection == TextDirection.rtl ? size.height * 0.62 : size.width - size.height * 0.62;
    final center = Offset(endX, size.height / 2);
    final glowRadius = size.height * 1.1;
    canvas.drawCircle(
      center,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.22), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: glowRadius)),
    );
    paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.07), cell: 40);
    final star = size.height * 0.78;
    for (final (dx, alpha) in [(-0.2, 0.55), (0.2, 0.3)]) {
      canvas.save();
      canvas.translate(center.dx + dx * star - star / 2, center.dy - star / 2);
      IslamicStarPainter(
        color: ColorsManager.secondry.withValues(alpha: alpha),
        strokeWidth: 1.1,
        withRings: true,
      ).paint(canvas, Size.square(star));
      canvas.restore();
    }
  }

  // Repaints only when the direction changes.
  @override
  bool shouldRepaint(covariant MutashabihatCardPainter oldDelegate) => oldDelegate.textDirection != textDirection;
}
