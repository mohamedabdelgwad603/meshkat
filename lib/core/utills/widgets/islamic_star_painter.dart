import 'package:flutter/material.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';

// Paints a shamsa, the lobed medallion with an eight-point star used in illuminated Qurans; withRings adds a fine outer ring.
class IslamicStarPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool withRings;
  final double cornerRadius;
  final double innerRingRatio;

  // Creates the painter with stroke color, width and ring option; cornerRadius and innerRingRatio are kept for older callers.
  const IslamicStarPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.withRings = false,
    this.cornerRadius = 0,
    this.innerRingRatio = 0.15,
  });

  // Draws the medallion centred in the canvas.
  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide * (withRings ? 0.4 : 0.46);
    paintShamsa(canvas, size.center(Offset.zero), radius, color, strokeWidth: strokeWidth, outerRing: withRings);
  }

  // Repaints only when the visual parameters change.
  @override
  bool shouldRepaint(covariant IslamicStarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth || oldDelegate.withRings != withRings;
}

// Displays a decorative shamsa medallion of the given size and opacity.
class IslamicStar extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;
  final bool withRings;
  final double opacity;
  final double innerRingRatio;

  // Creates a decorative medallion.
  const IslamicStar({
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 1,
    this.withRings = false,
    this.opacity = 1,
    this.innerRingRatio = 0.15,
  });

  // Builds the medallion inside an excluded-from-semantics box.
  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: Size.square(size),
          painter: IslamicStarPainter(
            color: color,
            strokeWidth: strokeWidth,
            withRings: withRings,
            innerRingRatio: innerRingRatio,
          ),
        ),
      ),
    );
  }
}
