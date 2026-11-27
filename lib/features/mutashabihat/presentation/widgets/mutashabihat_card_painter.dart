import 'package:flutter/material.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';

// Paints the similar-phrases card motif: two overlapping gold shamsas, like two matching verses, on the end side.
class MutashabihatCardPainter extends CustomPainter {
  final TextDirection textDirection;

  // Creates the painter; the medallions sit on the end side, away from the text.
  const MutashabihatCardPainter({required this.textDirection});

  // Draws the twin medallions.
  @override
  void paint(Canvas canvas, Size size) {
    final rtl = textDirection == TextDirection.rtl;
    final r = size.height * 0.3;
    final cx = rtl ? size.height * 0.62 : size.width - size.height * 0.62;
    final cy = size.height / 2;
    paintShamsa(canvas, Offset(cx - r * 0.45, cy), r, ColorsManager.secondry.withValues(alpha: 0.85), strokeWidth: 1);
    paintShamsa(canvas, Offset(cx + r * 0.45, cy), r, ColorsManager.secondry.withValues(alpha: 0.45), strokeWidth: 1);
  }

  // Repaints only when the direction changes.
  @override
  bool shouldRepaint(covariant MutashabihatCardPainter oldDelegate) => oldDelegate.textDirection != textDirection;
}
