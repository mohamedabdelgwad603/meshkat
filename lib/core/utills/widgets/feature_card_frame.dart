import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';

// Shared frame of the featured cards: a flat deep-green panel, its line-art motif, and a gold manuscript frame.
class FeatureCardFrame extends StatelessWidget {
  final CustomPainter background;
  final Widget child;
  final VoidCallback? onTap;
  final double? height;

  // Creates the frame; the motif is painted once, apart from content that redraws.
  const FeatureCardFrame({super.key, required this.background, required this.child, this.onTap, this.height});

  // Builds the panel with the motif under a tappable child and the frame on top.
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10.r);
    return SizedBox(
      height: height,
      child: Material(
        color: ColorsManager.primary,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            foregroundPainter: IlluminatedFramePainter(color: ColorsManager.goldBorder, radius: 10.r),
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
