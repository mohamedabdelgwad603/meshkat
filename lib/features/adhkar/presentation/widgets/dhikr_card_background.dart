import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Cream card behind one dhikr: a faint star lattice, a gold hairline and a small sun or crescent in the top corner.
class DhikrCardBackground extends StatelessWidget {
  final AdhkarKind kind;
  final Widget child;

  // Creates the background around the given child.
  const DhikrCardBackground({super.key, required this.kind, required this.child});

  // Builds the layered card: gradient, lattice, corner motif, then the content.
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColorsManager.surface, ColorsManager.greyBackground],
        ),
        border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(child: CustomPaint(painter: _DhikrCardPainter(kind: kind))),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

// Paints the faint lattice and the corner motif of a dhikr card.
class _DhikrCardPainter extends CustomPainter {
  final AdhkarKind kind;

  // Creates the painter for the given set.
  const _DhikrCardPainter({required this.kind});

  // Draws the lattice, then a sun for morning or a crescent for evening and sleep, cut by the top-left corner.
  @override
  void paint(Canvas canvas, Size size) {
    paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.06), cell: 44);
    final center = Offset(size.width * 0.02, 0);
    const radius = 26.0;
    final paint = Paint()
      ..color = ColorsManager.secondry.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    if (kind == AdhkarKind.morning) {
      canvas.drawCircle(center, radius * 0.55, paint);
      for (var i = 0; i < 7; i++) {
        final angle = math.pi * (i + 0.5) / 7;
        final dir = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(center + dir * radius * 0.8, center + dir * radius * 1.15, paint);
      }
      return;
    }
    final moon = center + const Offset(radius * 0.6, radius * 0.45);
    canvas.saveLayer(Rect.fromCircle(center: moon, radius: radius), Paint());
    canvas.drawCircle(moon, radius * 0.55, paint..style = PaintingStyle.fill);
    canvas.drawCircle(
        moon + const Offset(radius * 0.24, -radius * 0.1), radius * 0.48, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  // Repaints only when the set changes.
  @override
  bool shouldRepaint(covariant _DhikrCardPainter oldDelegate) => oldDelegate.kind != kind;
}
