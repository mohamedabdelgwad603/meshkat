import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Vellum card behind one dhikr: a gold manuscript frame and a small sun or crescent in the top corner.
class DhikrCardBackground extends StatelessWidget {
  final AdhkarKind kind;
  final Widget child;

  // Creates the background around the given child.
  const DhikrCardBackground({super.key, required this.kind, required this.child});

  // Builds the flat surface with the corner motif behind and the frame in front of the content.
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: ColoredBox(
        color: ColorsManager.surface,
        child: CustomPaint(
          painter: _DhikrCornerPainter(kind: kind),
          foregroundPainter: IlluminatedFramePainter(color: ColorsManager.goldBorder, radius: 10.r),
          child: child,
        ),
      ),
    );
  }
}

// Paints a sun for morning or a crescent for evening and sleep near the top-left corner.
class _DhikrCornerPainter extends CustomPainter {
  final AdhkarKind kind;

  // Creates the painter for the given set.
  const _DhikrCornerPainter({required this.kind});

  // Draws the motif in faint gold line art.
  @override
  void paint(Canvas canvas, Size size) {
    const c = Offset(26, 24);
    final paint = Paint()
      ..color = ColorsManager.secondry.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    if (kind == AdhkarKind.morning) {
      canvas.drawCircle(c, 5, paint);
      for (var i = 0; i < 12; i++) {
        final a = 2 * math.pi * i / 12;
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(c + dir * 7.5, c + dir * (i.isEven ? 11 : 9.5), paint);
      }
      return;
    }
    canvas.saveLayer(Rect.fromCircle(center: c, radius: 12), Paint());
    canvas.drawCircle(c, 8, paint..style = PaintingStyle.fill);
    canvas.drawCircle(c + const Offset(3.6, -1.6), 6.8, Paint()..blendMode = BlendMode.clear);
    canvas.restore();
  }

  // Repaints only when the set changes.
  @override
  bool shouldRepaint(covariant _DhikrCornerPainter oldDelegate) => oldDelegate.kind != kind;
}
