import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/star_lattice.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Paints the scene behind an adhkar home card, all in the app's deep green: sunrise for morning, dusk with a crescent for evening, a starry night for sleep.
class AdhkarScenePainter extends CustomPainter {
  final AdhkarKind kind;
  final TextDirection textDirection;

  // Creates the painter; the sun or moon sits on the end side so it never sits under the icon.
  const AdhkarScenePainter({required this.kind, required this.textDirection});

  // Draws the sky, the lattice and the kind's sky objects.
  @override
  void paint(Canvas canvas, Size size) {
    final rtl = textDirection == TextDirection.rtl;
    final endX = rtl ? size.width * 0.22 : size.width * 0.78;
    final cornerX = rtl ? size.width * 0.1 : size.width * 0.9;
    switch (kind) {
      case AdhkarKind.morning:
        _paintSky(canvas, size, const [ColorsManager.primaryMiddle, ColorsManager.brandDeep, ColorsManager.brandDeep]);
        _paintHorizonGlow(canvas, size, Offset(cornerX, size.height * 1.05), 0.42);
        paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.08), cell: 40);
        _paintSun(canvas, Offset(cornerX, size.height * 1.02), size.width * 0.14);
      case AdhkarKind.evening:
        _paintSky(canvas, size, const [ColorsManager.primaryMiddle, ColorsManager.brandDeep, ColorsManager.brandDeep]);
        _paintHorizonGlow(canvas, size, Offset(size.width / 2, size.height * 1.05), 0.35);
        paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.08), cell: 40);
        _paintStars(canvas, size, count: 10, maxY: 0.45, seed: 3);
        _paintCrescent(canvas, Offset(endX, size.height * 0.26), size.width * 0.07);
      case AdhkarKind.sleep:
        _paintSky(canvas, size, const [ColorsManager.nightSky, ColorsManager.nightSky, ColorsManager.primaryMiddle]);
        paintStarLattice(canvas, size, ColorsManager.secondry.withValues(alpha: 0.07), cell: 40);
        _paintStars(canvas, size, count: 26, maxY: 0.85, seed: 11);
        _paintCrescent(canvas, Offset(endX, size.height * 0.3), size.width * 0.09);
        _paintCloud(
            canvas,
            Offset(endX + (textDirection == TextDirection.rtl ? 1 : -1) * size.width * 0.12, size.height * 0.42),
            size.width * 0.1);
    }
  }

  // Fills the card with a top-to-bottom gradient of the given colors.
  void _paintSky(Canvas canvas, Size size, List<Color> colors) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader =
            LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors).createShader(rect),
    );
  }

  // Adds a warm glow of the given strength around a point near the bottom edge.
  void _paintHorizonGlow(Canvas canvas, Size size, Offset center, double alpha) {
    final radius = size.width * 0.8;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: alpha), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  // Draws a half-risen sun with a soft halo and thin rays.
  void _paintSun(Canvas canvas, Offset center, double radius) {
    final halo = radius * 2.6;
    canvas.drawCircle(
      center,
      halo,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.45), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: halo)),
    );
    final ray = Paint()
      ..color = ColorsManager.secondry.withValues(alpha: 0.45)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 9; i++) {
      final angle = math.pi + math.pi * (i + 0.5) / 9;
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(center + dir * radius * 1.3, center + dir * radius * 1.6, ray);
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(colors: [ColorsManager.windowLight, ColorsManager.dawnGlow])
            .createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  // Scatters small stars in the upper part, always in the same places.
  void _paintStars(Canvas canvas, Size size, {required int count, required double maxY, required int seed}) {
    final random = math.Random(seed);
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      paint.color = ColorsManager.starLight.withValues(alpha: 0.3 + random.nextDouble() * 0.5);
      final at = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height * maxY);
      canvas.drawCircle(at, 0.6 + random.nextDouble() * 1.0, paint);
    }
  }

  // Draws a gold crescent with a faint halo by cutting a shifted circle out of a full one.
  void _paintCrescent(Canvas canvas, Offset center, double radius) {
    final halo = Rect.fromCircle(center: center, radius: radius * 3);
    canvas.drawCircle(
      center,
      radius * 3,
      Paint()
        ..shader = RadialGradient(
          colors: [ColorsManager.dawnGlow.withValues(alpha: 0.2), ColorsManager.dawnGlow.withValues(alpha: 0)],
        ).createShader(halo),
    );
    canvas.saveLayer(Rect.fromCircle(center: center, radius: radius * 1.2), Paint());
    canvas.drawCircle(center, radius, Paint()..color = ColorsManager.windowLight);
    canvas.drawCircle(
        center + Offset(radius * 0.42, -radius * 0.18), radius * 0.86, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  // Draws a small soft cloud drifting by the moon.
  void _paintCloud(Canvas canvas, Offset center, double width) {
    final paint = Paint()..color = ColorsManager.mutedOnDark.withValues(alpha: 0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: width * 2, height: width * 0.5), Radius.circular(width * 0.25)),
      paint,
    );
    canvas.drawCircle(center + Offset(-width * 0.3, -width * 0.25), width * 0.35, paint);
    canvas.drawCircle(center + Offset(width * 0.25, -width * 0.3), width * 0.45, paint);
  }

  // Repaints only when the kind or direction changes.
  @override
  bool shouldRepaint(covariant AdhkarScenePainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.textDirection != textDirection;
}
