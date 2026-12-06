import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';

// Green backdrop of the next prayer card: a star lattice, a gold mihrab arch framing the content and two hanging lanterns.
class NextPrayerBackground extends StatelessWidget {
  final Widget child;

  // Creates the background around the given child.
  const NextPrayerBackground({super.key, required this.child});

  // Builds the painted backdrop once, isolated from the countdown that redraws every second.
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(child: ExcludeSemantics(child: CustomPaint(painter: _NextPrayerPainter()))),
        ),
        child,
      ],
    );
  }
}

// Paints the gradient, lattice, mihrab arch and lanterns.
class _NextPrayerPainter extends CustomPainter {
  // Creates the painter.
  const _NextPrayerPainter();

  // Draws every layer from back to front.
  @override
  void paint(Canvas canvas, Size size) {
    _paintGradient(canvas, size);
    paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.07));
    _paintArch(canvas, size);
    final lanternSize = math.min(size.width * 0.07, size.height * 0.16);
    _paintLantern(canvas, Offset(size.width * 0.09, 0), size.height * 0.2, lanternSize);
    _paintLantern(canvas, Offset(size.width * 0.91, 0), size.height * 0.32, lanternSize);
  }

  // Fills a deep green gradient with a soft gold light from the top centre.
  void _paintGradient(Canvas canvas, Size size) {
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
    final glow = Offset(size.width / 2, size.height * 0.15);
    final radius = size.width * 0.6;
    canvas.drawCircle(
      glow,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.14), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: glow, radius: radius)),
    );
  }

  // Draws a pointed mihrab arch in a double gold line, rising from the bottom edge around the content.
  void _paintArch(Canvas canvas, Size size) {
    final cx = size.width / 2;
    for (final (inset, alpha) in [(0.0, 0.4), (7.0, 0.18)]) {
      final half = size.width * 0.3 - inset;
      final shoulder = size.height * 0.42 + inset * 0.6;
      final apex = size.height * 0.06 + inset;
      final path = Path()
        ..moveTo(cx - half, size.height)
        ..lineTo(cx - half, shoulder)
        ..cubicTo(
            cx - half, shoulder - (shoulder - apex) * 0.55, cx - half * 0.35, apex + (shoulder - apex) * 0.2, cx, apex)
        ..cubicTo(cx + half * 0.35, apex + (shoulder - apex) * 0.2, cx + half, shoulder - (shoulder - apex) * 0.55,
            cx + half, shoulder)
        ..lineTo(cx + half, size.height);
      canvas.drawPath(
        path,
        Paint()
          ..color = ColorsManager.secondry.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
    final finial = Offset(cx, size.height * 0.06 - 5);
    canvas.drawCircle(finial, 2.2, Paint()..color = ColorsManager.secondry.withValues(alpha: 0.55));
  }

  // Draws a lantern hanging on a thin chain: glow, cap, hexagonal glass body with lit core, and a bottom tip.
  void _paintLantern(Canvas canvas, Offset top, double chain, double width) {
    final gold = Paint()..color = ColorsManager.secondry.withValues(alpha: 0.75);
    canvas.drawLine(top, top + Offset(0, chain), gold..strokeWidth = 0.8);
    final bodyTop = top.dy + chain + width * 0.35;
    final bodyHeight = width * 1.25;
    final center = Offset(top.dx, bodyTop + bodyHeight / 2);
    final haloRadius = width * 2.4;
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.3), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );
    final x = top.dx;
    final w = width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(x, top.dy + chain)
        ..lineTo(x + w * 0.8, bodyTop)
        ..lineTo(x - w * 0.8, bodyTop)
        ..close(),
      gold,
    );
    final body = Path()
      ..moveTo(x - w * 0.8, bodyTop)
      ..lineTo(x + w * 0.8, bodyTop)
      ..lineTo(x + w, bodyTop + bodyHeight * 0.3)
      ..lineTo(x + w * 0.8, bodyTop + bodyHeight)
      ..lineTo(x - w * 0.8, bodyTop + bodyHeight)
      ..lineTo(x - w, bodyTop + bodyHeight * 0.3)
      ..close();
    canvas.drawPath(body, Paint()..color = ColorsManager.windowLight.withValues(alpha: 0.85));
    canvas.drawPath(
      body,
      Paint()
        ..color = ColorsManager.secondryDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    canvas.drawLine(
        Offset(x, bodyTop),
        Offset(x, bodyTop + bodyHeight),
        Paint()
          ..color = ColorsManager.secondryDark.withValues(alpha: 0.6)
          ..strokeWidth = 0.7);
    canvas.drawPath(
      Path()
        ..moveTo(x - w * 0.8, bodyTop + bodyHeight)
        ..lineTo(x + w * 0.8, bodyTop + bodyHeight)
        ..lineTo(x, bodyTop + bodyHeight + width * 0.4)
        ..close(),
      gold,
    );
  }

  // The scene never changes.
  @override
  bool shouldRepaint(covariant _NextPrayerPainter oldDelegate) => false;
}
