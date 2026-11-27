import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';

// Paints the Fajr scene in flat colors: a night sky with stars and a crescent over a mosque skyline and a gold horizon rule.
class FajrDawnPainter extends CustomPainter {
  final double skyline;
  final bool showMoon;
  final double patternOpacity;
  final double mosqueScale;
  final double mosqueX;

  // Creates the painter; skyline is where the mosque stands as a fraction of the height, mosqueX its centre as a fraction of the width.
  const FajrDawnPainter({
    this.skyline = 0.42,
    this.showMoon = true,
    this.patternOpacity = 0.06,
    this.mosqueScale = 1,
    this.mosqueX = 0.5,
  });

  // Draws the sky, the stars, the moon and the skyline in that order.
  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height * skyline;
    _paintSky(canvas, size, base);
    _paintStars(canvas, size, base);
    if (showMoon) _paintCrescent(canvas, Offset(size.width * 0.82, base * 0.28), size.width * 0.045);
    _paintMosque(canvas, size, base);
    _paintGround(canvas, size, base);
  }

  // Fills the night sky with one flat color.
  void _paintSky(Canvas canvas, Size size, double base) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ColorsManager.nightSky);
  }

  // Fills the ground below the mosque flat and draws a fine gold rule along the horizon.
  void _paintGround(Canvas canvas, Size size, double base) {
    final ground = Rect.fromLTRB(0, base + size.width * 0.03, size.width, size.height);
    canvas.drawRect(ground, Paint()..color = ColorsManager.mosqueSilhouette);
    canvas.drawLine(
      Offset(0, ground.top),
      Offset(size.width, ground.top),
      Paint()
        ..color = ColorsManager.secondry.withValues(alpha: 0.5)
        ..strokeWidth = 0.8,
    );
  }

  // Scatters small stars in the upper sky, always in the same places, fading toward the horizon.
  void _paintStars(Canvas canvas, Size size, double base) {
    final random = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < 46; i++) {
      final dy = random.nextDouble() * base * 0.8;
      final fade = 1 - dy / (base * 0.8);
      paint.color = ColorsManager.starLight.withValues(alpha: (0.25 + random.nextDouble() * 0.55) * fade);
      canvas.drawCircle(Offset(random.nextDouble() * size.width, dy), 0.6 + random.nextDouble() * 1.1, paint);
    }
  }

  // Draws a flat gold crescent by cutting a shifted circle out of a full one.
  void _paintCrescent(Canvas canvas, Offset center, double radius) {
    canvas.saveLayer(Rect.fromCircle(center: center, radius: radius * 1.2), Paint());
    canvas.drawCircle(center, radius, Paint()..color = ColorsManager.windowLight);
    canvas.drawCircle(
        center + Offset(radius * 0.42, -radius * 0.18), radius * 0.86, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  // Draws the mosque: a central onion dome, side domes and two minarets with lit arched windows and a gold rim.
  void _paintMosque(Canvas canvas, Size size, double base) {
    final w = size.width;
    canvas.save();
    canvas.translate(w * mosqueX, base);
    canvas.scale(mosqueScale);
    canvas.translate(-w / 2, -base);
    final body = Paint()..color = ColorsManager.mosqueSilhouette;
    final rim = Paint()
      ..color = ColorsManager.dawnGlow.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final silhouette = Path()
      ..addRect(Rect.fromLTRB(0, base + w * 0.02, w, size.height))
      ..addRect(Rect.fromLTRB(w * 0.08, base - w * 0.02, w * 0.92, base + w * 0.03))
      ..addPath(_dome(Offset(w * 0.5, base - w * 0.02), w * 0.15, w * 0.2, drum: w * 0.05), Offset.zero)
      ..addPath(_dome(Offset(w * 0.33, base - w * 0.02), w * 0.07, w * 0.09, drum: w * 0.025), Offset.zero)
      ..addPath(_dome(Offset(w * 0.67, base - w * 0.02), w * 0.07, w * 0.09, drum: w * 0.025), Offset.zero)
      ..addPath(_minaret(Offset(w * 0.16, base + w * 0.02), w * 0.034, w * 0.34), Offset.zero)
      ..addPath(_minaret(Offset(w * 0.84, base + w * 0.02), w * 0.034, w * 0.34), Offset.zero);
    canvas.drawPath(silhouette, rim);
    canvas.drawPath(silhouette, body);
    _paintFinial(canvas, Offset(w * 0.5, base - w * 0.02 - w * 0.05 - w * 0.2), w * 0.012);
    final window = Paint()..color = ColorsManager.windowLight.withValues(alpha: 0.8);
    for (final x in [0.27, 0.38, 0.62, 0.73]) {
      canvas.drawPath(_arch(Offset(w * x, base + w * 0.02), w * 0.022, w * 0.045), window);
    }
    canvas.drawPath(_arch(Offset(w * 0.5, base + w * 0.03), w * 0.04, w * 0.08), window);
    canvas.restore();
  }

  // Returns an onion dome on a drum, with its base centre at the given point.
  Path _dome(Offset baseCenter, double halfWidth, double height, {required double drum}) {
    final x = baseCenter.dx;
    final top = baseCenter.dy - drum;
    final path = Path()..addRect(Rect.fromLTRB(x - halfWidth * 0.9, top, x + halfWidth * 0.9, baseCenter.dy));
    return path
      ..moveTo(x - halfWidth, top)
      ..cubicTo(x - halfWidth * 1.15, top - height * 0.55, x - halfWidth * 0.35, top - height * 0.75, x, top - height)
      ..cubicTo(
          x + halfWidth * 0.35, top - height * 0.75, x + halfWidth * 1.15, top - height * 0.55, x + halfWidth, top)
      ..close();
  }

  // Returns a minaret: a slim shaft with two balconies and a pointed cap, standing on the given point.
  Path _minaret(Offset foot, double width, double height) {
    final x = foot.dx;
    final top = foot.dy - height;
    final half = width / 2;
    return Path()
      ..addRect(Rect.fromLTRB(x - half, top + width * 1.6, x + half, foot.dy))
      ..addRect(Rect.fromLTRB(x - half * 1.5, top + height * 0.38, x + half * 1.5, top + height * 0.38 + width * 0.35))
      ..addRect(Rect.fromLTRB(x - half * 1.4, top + width * 1.6, x + half * 1.4, top + width * 1.95))
      ..moveTo(x - half * 1.1, top + width * 1.6)
      ..lineTo(x, top)
      ..lineTo(x + half * 1.1, top + width * 1.6)
      ..close();
  }

  // Returns an arched window whose bottom centre is at the given point.
  Path _arch(Offset bottom, double halfWidth, double height) => Path()
    ..moveTo(bottom.dx - halfWidth, bottom.dy)
    ..lineTo(bottom.dx - halfWidth, bottom.dy - height + halfWidth)
    ..arcToPoint(Offset(bottom.dx + halfWidth, bottom.dy - height + halfWidth), radius: Radius.circular(halfWidth))
    ..lineTo(bottom.dx + halfWidth, bottom.dy)
    ..close();

  // Draws the small gold crescent finial on top of the main dome.
  void _paintFinial(Canvas canvas, Offset tip, double radius) {
    final gold = Paint()
      ..color = ColorsManager.secondry
      ..strokeWidth = 1.2;
    canvas.drawLine(tip, tip - Offset(0, radius * 2.2), gold);
    _paintCrescent(canvas, tip - Offset(0, radius * 3.2), radius);
  }

  // Repaints only when the layout options change.
  @override
  bool shouldRepaint(covariant FajrDawnPainter oldDelegate) =>
      oldDelegate.skyline != skyline ||
      oldDelegate.showMoon != showMoon ||
      oldDelegate.patternOpacity != patternOpacity ||
      oldDelegate.mosqueScale != mosqueScale ||
      oldDelegate.mosqueX != mosqueX;
}

// Fills its area with the Fajr dawn scene behind the given child.
class FajrDawnBackground extends StatelessWidget {
  final Widget child;
  final double skyline;
  final bool showMoon;
  final double mosqueScale;
  final double mosqueX;

  // Creates the background; skyline is where the mosque stands as a fraction of the height.
  const FajrDawnBackground({
    super.key,
    required this.child,
    this.skyline = 0.42,
    this.showMoon = true,
    this.mosqueScale = 1,
    this.mosqueX = 0.5,
  });

  // Returns the distance from the top to where the ground starts, for laying content out around the mosque.
  static double groundTop(Size size, double skyline) => size.height * skyline + size.width * 0.03;

  // Builds the painted scene under the child.
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: ExcludeSemantics(
            child: CustomPaint(
              painter:
                  FajrDawnPainter(skyline: skyline, showMoon: showMoon, mosqueScale: mosqueScale, mosqueX: mosqueX),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
