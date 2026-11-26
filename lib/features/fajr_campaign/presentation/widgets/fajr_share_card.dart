import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_dawn_painter.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_store_qr_row.dart';

// Square «أنا في مبادرة الفجر» image over the dawn mosque scene, with the streak above the mosque and scannable store links on the ground.
class FajrShareCard extends StatelessWidget {
  final int streak;

  // Creates the card for the given streak.
  const FajrShareCard({super.key, required this.streak});

  // Builds the card.
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28.r),
      child: SizedBox(
        width: 300.r,
        height: 360.r,
        child: FajrDawnBackground(
          skyline: 0.66,
          mosqueScale: 0.5,
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              children: [
                verticalSpace(6.h),
                CustomText(
                  text: TextManager.fajrShareImageTitle,
                  style: getBoldStyle(
                      context: context, fontSize: 18.sp, color: ColorsManager.white, fontFamily: FontManager.heading),
                ),
                verticalSpace(14.h),
                CustomText(
                  text: localizedDigits(context, streak),
                  translate: false,
                  style: getBoldStyle(context: context, fontSize: 56.sp, color: ColorsManager.secondry, height: 1),
                ),
                CustomText(
                  text: TextManager.fajrShareDays,
                  style: getSemiBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.white),
                ),
                const Spacer(),
                const FajrStoreQrRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
