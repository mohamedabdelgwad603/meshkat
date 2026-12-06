import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/app_logo.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// First-launch welcome: the logo, "Choose your language" and what the choice affects.
class LanguageHeader extends StatelessWidget {
  // Creates the header.
  const LanguageHeader({super.key});

  // Builds the centered logo, title and hint.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 8.h),
      child: Column(
        children: [
          AppLogo(size: 64.r),
          verticalSpace(12.h),
          CustomText(
            text: TextManager.languageTitle,
            textAlign: TextAlign.center,
            style: getBoldStyle(
              context: context,
              fontSize: 24.sp,
              color: ColorsManager.primaryText,
              fontFamily: FontManager.heading,
            ),
          ),
          verticalSpace(6.h),
          CustomText(
            text: TextManager.languageHint,
            textAlign: TextAlign.center,
            style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey, height: 1.6),
          ),
        ],
      ),
    );
  }
}
