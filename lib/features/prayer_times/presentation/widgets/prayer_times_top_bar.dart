import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Back button, title and an optional trailing action for the prayer-times screens.
class PrayerTimesTopBar extends StatelessWidget {
  final String title;
  final IconData? actionIcon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool onDark;

  // Creates the bar; onDark switches to light text and icons for dark backgrounds.
  const PrayerTimesTopBar({
    super.key,
    required this.title,
    this.actionIcon,
    this.actionLabel,
    this.onAction,
    this.onDark = false,
  });

  // Builds the row.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
      child: Row(
        children: [
          RoundIconButton(
            icon: AppIcons.back,
            semanticLabel: TextManager.backAction,
            iconColor: onDark ? ColorsManager.white : ColorsManager.primaryText,
            onPressed: () => context.pop(),
          ),
          horizontalSpace(8.w),
          Expanded(
            child: CustomText(
              text: title,
              maxLines: 1,
              style: getBoldStyle(
                context: context,
                fontSize: 20.sp,
                color: onDark ? ColorsManager.white : ColorsManager.primaryText,
                fontFamily: FontManager.heading,
              ),
            ),
          ),
          if (actionIcon != null)
            RoundIconButton(
              icon: actionIcon!,
              semanticLabel: actionLabel ?? title,
              iconColor: onDark ? ColorsManager.secondry : ColorsManager.primaryText,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}
