import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/islamic_star_painter.dart';

// Title above a group of home cards: a small gold star, the title, and a fading gold rule.
class HomeSectionTitle extends StatelessWidget {
  final String title;

  // Creates the title for the given translation key.
  const HomeSectionTitle({super.key, required this.title});

  // Builds the star, title and rule in one row.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          IslamicStar(size: 18.r, color: ColorsManager.secondry, strokeWidth: 1.4),
          horizontalSpace(8.w),
          CustomText(
            text: title,
            style: getBoldStyle(
              context: context,
              fontSize: 18.sp,
              color: ColorsManager.primaryText,
              fontFamily: FontManager.heading,
            ),
          ),
          horizontalSpace(12.w),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [ColorsManager.goldBorder, ColorsManager.goldBorder.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
