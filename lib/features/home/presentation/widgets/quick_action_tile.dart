import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Rounded icon tile with a label of up to two lines, used in the home shortcuts strip.
class QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  // Creates the tile; its width comes from the strip around it.
  const QuickActionTile({super.key, required this.icon, required this.label, required this.onTap});

  // Builds the icon square and label.
  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Column(
            children: [
              Container(
                width: 60.r,
                height: 60.r,
                decoration: BoxDecoration(
                  color: ColorsManager.surface,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
                  boxShadow: [BoxShadow(color: ColorsManager.shadow, blurRadius: 10.r, offset: Offset(0, 3.h))],
                ),
                child: Icon(icon, size: 26.r, color: ColorsManager.primaryText),
              ),
              verticalSpace(8.h),
              CustomText(
                text: label,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: getSemiBoldStyle(context: context, fontSize: 12.sp, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
