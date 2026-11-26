import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';

// Rounded gold-outlined square holding a gold icon, used on the featured home cards.
class FeatureIconBadge extends StatelessWidget {
  final IconData icon;

  // Creates the badge.
  const FeatureIconBadge({super.key, required this.icon});

  // Builds the translucent square with its icon.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.r,
      height: 40.r,
      decoration: BoxDecoration(
        color: ColorsManager.whiteOverlay,
        borderRadius: BorderRadius.circular(13.r),
        border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
      ),
      child: Icon(icon, size: 20.r, color: ColorsManager.secondry),
    );
  }
}
