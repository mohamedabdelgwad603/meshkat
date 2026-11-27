import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';

// Vellum card framed like a manuscript page: flat surface, a double gold rule and small corner lozenges, no shadow.
class ManuscriptCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  // Creates the card around the given child.
  const ManuscriptCard({super.key, required this.child, this.padding, this.onTap});

  // Builds the surface, the frame painted over its edge and the padded content.
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10.r);
    return Material(
      color: ColorsManager.surface,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          foregroundPainter: IlluminatedFramePainter(color: ColorsManager.goldBorder, radius: 10.r),
          child: Padding(padding: padding ?? EdgeInsets.all(18.r), child: child),
        ),
      ),
    );
  }
}
