import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Explains, before anything is typed, that plain letters without diacritics are enough.
class AyahSearchIntro extends StatelessWidget {
  // Creates the explanation.
  const AyahSearchIntro({super.key});

  // Builds the icon and the explanation.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(32.w, 48.h, 32.w, 0),
      child: Column(
        children: [
          Icon(AppIcons.search, size: 40.r, color: ColorsManager.secondry),
          verticalSpace(16.h),
          CustomText(
            text: TextManager.ayahSearchTitle,
            textAlign: TextAlign.center,
            style: getBoldStyle(context: context, fontSize: 18.sp, color: ColorsManager.primaryText),
          ),
          verticalSpace(8.h),
          CustomText(
            text: TextManager.ayahSearchIntro,
            textAlign: TextAlign.center,
            style: getRegularStyle(context: context, fontSize: 14.sp, color: ColorsManager.grey, height: 1.7),
          ),
        ],
      ),
    );
  }
}
