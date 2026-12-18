import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Quiet gold link under the surah search box, «أو ابحث في نصوص الآيات», that opens the ayah search.
class AyahSearchLink extends StatelessWidget {
  // Creates the link.
  const AyahSearchLink({super.key});

  // Builds the tappable line with an icon, the label and a small arrow.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: () => context.pushNamed(PageName.ayahSearch),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.book, size: 16.r, color: ColorsManager.secondryDark),
            horizontalSpace(6.w),
            Flexible(
              child: CustomText(
                text: TextManager.ayahSearchLink,
                maxLines: 1,
                style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondryDark),
              ),
            ),
            horizontalSpace(2.w),
            Icon(AppIcons.chevron, size: 14.r, color: ColorsManager.secondryDark),
          ],
        ),
      ),
    );
  }
}
