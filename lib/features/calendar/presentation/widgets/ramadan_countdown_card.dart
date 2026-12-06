import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/feature_card_frame.dart';
import 'package:mishkat/features/calendar/data/models/ramadan_countdown_model.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';
import 'package:mishkat/features/calendar/presentation/widgets/ramadan_lanterns_painter.dart';

// Night-sky card with hanging lanterns showing the days left until Ramadan and when it begins.
class RamadanCountdownCard extends StatelessWidget {
  final RamadanCountdownModel countdown;
  final VoidCallback? onTap;

  // Creates the card.
  const RamadanCountdownCard({super.key, required this.countdown, this.onTap});

  // Builds the title, the large number of days, Ramadan's dates and the calendar note over the lanterns.
  @override
  Widget build(BuildContext context) {
    return FeatureCardFrame(
      height: 122.h,
      onTap: onTap,
      background: RamadanLanternsPainter(textDirection: Directionality.of(context)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: TextManager.ramadanCountdownTitle,
                    style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: CustomText(
                      text: localizedDigits(context, countdown.daysLeft),
                      translate: false,
                      style: getBoldStyle(
                        context: context,
                        fontSize: 36.sp,
                        color: ColorsManager.secondry,
                        fontFamily: FontManager.heading,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const Spacer(),
                  CustomText(
                    text: hijriMonthTitle(context, countdown.hijriYear, 9),
                    translate: false,
                    maxLines: 1,
                    style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.white),
                  ),
                  CustomText(
                    text: TextManager.ramadanCountdownStarts,
                    args: [formatGregorianDate(context, countdown.firstDay)],
                    maxLines: 1,
                    style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.mutedOnDark),
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
