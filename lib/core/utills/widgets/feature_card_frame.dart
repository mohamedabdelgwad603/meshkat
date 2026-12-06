import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';

// Shared frame of the featured home cards: rounded corners, a gold hairline, a soft shadow and a painted background.
class FeatureCardFrame extends StatelessWidget {
  final CustomPainter background;
  final Widget child;
  final VoidCallback? onTap;
  final double? height;

  // Creates the frame; the background is painted once, apart from content that redraws.
  const FeatureCardFrame({super.key, required this.background, required this.child, this.onTap, this.height});

  // Builds the clipped card with the painted background under a tappable child, the gold hairline drawn on top.
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: ColorsManager.primaryMiddle,
        borderRadius: radius,
        boxShadow: [BoxShadow(color: ColorsManager.shadow, blurRadius: 18.r, offset: Offset(0, 6.h))],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          color: ColorsManager.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(child: ExcludeSemantics(child: CustomPaint(painter: background))),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
