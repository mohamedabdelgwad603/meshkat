import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Coloured notice with an icon, a message and an optional action button.
class FajrBanner extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool warning;

  // Creates the banner; warning ones are red, informational ones gold.
  const FajrBanner({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.warning = true,
  });

  // Builds the banner.
  @override
  Widget build(BuildContext context) {
    final color = warning ? ColorsManager.red : ColorsManager.secondryDark;
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 8.w, 12.h),
      decoration: BoxDecoration(
        color: warning ? ColorsManager.redLight : ColorsManager.goldOverlay,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: color),
          horizontalSpace(10.w),
          Expanded(
            child: CustomText(
              text: message,
              style: getMediumStyle(context: context, fontSize: 12.sp, color: color, height: 1.5),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              child:
                  CustomText(text: actionLabel!, style: getBoldStyle(context: context, fontSize: 13.sp, color: color)),
            ),
        ],
      ),
    );
  }
}
