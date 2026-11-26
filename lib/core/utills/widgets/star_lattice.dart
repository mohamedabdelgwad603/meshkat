import 'dart:math' as math;

import 'package:flutter/material.dart';

// Tiles eight-point stars (two rotated squares) joined by short lines across the canvas, the app's background pattern.
void paintStarLattice(Canvas canvas, Size size, Color color, {double cell = 42}) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8;
  final half = cell * 0.28;
  final square = Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2);
  for (var y = 0.0; y < size.height + cell; y += cell) {
    for (var x = 0.0; x < size.width + cell; x += cell) {
      final c = Offset(x, y);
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
