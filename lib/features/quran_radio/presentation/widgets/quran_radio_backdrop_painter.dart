import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';

// Paints the radio backdrop: a deep green gradient, a faint star lattice and a soft gold light at the given point.
class QuranRadioBackdropPainter extends CustomPainter {
  final Alignment glowAt;

  // Creates the painter with the place of the gold light.
  const QuranRadioBackdropPainter({this.glowAt = Alignment.center});

  // Draws the gradient, the lattice, then the glow.
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColorsManager.primaryMiddle, ColorsManager.brandDeep, ColorsManager.primaryMiddle],
        ).createShader(rect),
    );
    paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.06), cell: 40);
    final glow = glowAt.withinRect(rect);
    final radius = size.shortestSide * 0.9;
    canvas.drawCircle(
      glow,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.18), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: glow, radius: radius)),
    );
  }

  // Repaints only when the light moves.
  @override
  bool shouldRepaint(covariant QuranRadioBackdropPainter oldDelegate) => oldDelegate.glowAt != glowAt;
}
