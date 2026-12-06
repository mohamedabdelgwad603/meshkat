import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/islamic_star_painter.dart';

// Cream card of the Fajr campaign with a faint eight-point-star lattice, a gold hairline and a star in the corner; text stays fully readable.
class FajrPatternCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  // Creates the card around the given child.
  const FajrPatternCard({super.key, required this.child, this.padding});

  // Builds the layered card: background, lattice, corner star, the content, and the gold hairline drawn on top.
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColorsManager.surface, ColorsManager.greyBackground],
        ),
        boxShadow: [BoxShadow(color: ColorsManager.shadow, blurRadius: 18.r, offset: Offset(0, 6.h))],
      ),
      position: DecorationPosition.background,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              const Positioned.fill(
                child: RepaintBoundary(child: ExcludeSemantics(child: CustomPaint(painter: StarLatticePainter()))),
              ),
              PositionedDirectional(
                top: -18.r,
                end: -18.r,
                child: IslamicStar(
                    size: 64.r, color: ColorsManager.secondry, strokeWidth: 1, withRings: true, opacity: 0.35),
              ),
              Padding(padding: padding ?? EdgeInsets.all(16.r), child: child),
            ],
          ),
        ),
      ),
    );
  }
}

// Tiles very faint gold eight-point stars joined by short lines, the lattice used behind campaign cards.
class StarLatticePainter extends CustomPainter {
  final double opacity;
  final double cell;

  // Creates the painter.
  const StarLatticePainter({this.opacity = 0.07, this.cell = 44});

  // Draws the lattice across the whole area.
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ColorsManager.secondry.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final half = cell * 0.28;
    for (var y = 0.0; y < size.height + cell; y += cell) {
      for (var x = 0.0; x < size.width + cell; x += cell) {
        final c = Offset(x, y);
        final square = Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2);
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.drawRect(square, paint);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(square, paint);
        canvas.restore();
        canvas.drawLine(c + Offset(half * 1.41, 0), c + Offset(cell - half * 1.41, 0), paint);
        canvas.drawLine(c + Offset(0, half * 1.41), c + Offset(0, cell - half * 1.41), paint);
      }
    }
  }

  // Repaints only when the look changes.
  @override
  bool shouldRepaint(covariant StarLatticePainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.cell != cell;
}
