import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Small pill on the home card naming one section; the highlighted one is gold and carries a «new» tag.
class ClassicsHomeChip extends StatelessWidget {
  final String label;
  final bool highlighted;
  final VoidCallback onTap;

  // Creates the chip.
  const ClassicsHomeChip({super.key, required this.label, required this.onTap, this.highlighted = false});

  // Builds the pill.
  @override
  Widget build(BuildContext context) {
    final foreground = highlighted ? ColorsManager.primaryMiddle : ColorsManager.secondry;
    return Material(
      color: highlighted ? ColorsManager.secondry : ColorsManager.whiteOverlay,
      shape: StadiumBorder(
        side: BorderSide(color: highlighted ? ColorsManager.secondry : ColorsManager.goldBorder, width: 0.8),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomText(
                text: label,
                style: getSemiBoldStyle(context: context, fontSize: 11.sp, color: foreground),
              ),
              if (highlighted) ...[
                horizontalSpace(6.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: ColorsManager.primaryMiddle,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: CustomText(
                    text: TextManager.classicsNewBadge,
                    style: getBoldStyle(context: context, fontSize: 9.sp, color: ColorsManager.secondry),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
