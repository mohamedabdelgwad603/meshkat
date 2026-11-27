import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';

// Paints the flat night panel of the today's-date cards with a faint arabesque band along the bottom.
class CalendarScenePainter extends CustomPainter {
  // Creates the painter.
  const CalendarScenePainter();

  // Draws the panel and the band.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ColorsManager.nightSky);
    paintVineBand(
      canvas,
      Rect.fromLTWH(10, size.height - 22, size.width - 20, 14),
      ColorsManager.secondry.withValues(alpha: 0.35),
    );
  }

  // The scene never changes.
  @override
  bool shouldRepaint(covariant CalendarScenePainter oldDelegate) => false;
}
