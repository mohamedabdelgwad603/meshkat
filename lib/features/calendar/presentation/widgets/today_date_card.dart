import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/feature_card_frame.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_scene_painter.dart';
import 'package:mishkat/features/calendar/presentation/widgets/moon_phase_painter.dart';

// Night-sky card with today's weekday, Hijri and Gregorian dates, any occasion, and the moon as it looks tonight.
class TodayDateCard extends StatelessWidget {
  final CalendarDayModel today;
  final VoidCallback? onTap;
  final Widget? footer;

  // Creates the card; onTap adds a chevron and opens the calendar, and footer is shown under the dates.
  const TodayDateCard({super.key, required this.today, this.onTap, this.footer});

  // Builds the scene, the dates on the start side, the moon on the end side and the optional footer below.
  @override
  Widget build(BuildContext context) {
    return FeatureCardFrame(
      onTap: onTap,
      background: const CalendarScenePainter(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 16.h, 12.w, 16.h),
            child: Row(
              children: [
                Expanded(child: _TodayDates(today: today)),
                ExcludeSemantics(
                  child: CustomPaint(size: Size.square(84.r), painter: MoonPhasePainter(hijriDay: today.hijri.day)),
                ),
                if (onTap != null) Icon(AppIcons.chevron, size: 20.r, color: ColorsManager.mutedOnDark),
              ],
            ),
          ),
          if (footer != null) footer!,
        ],
      ),
    );
  }
}

// Label, weekday, Hijri date, Gregorian date and the occasion chip of today.
class _TodayDates extends StatelessWidget {
  final CalendarDayModel today;

  // Creates the dates column.
  const _TodayDates({required this.today});

  // Builds the lines from the smallest label to the large Hijri date.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: TextManager.calendarTodayLabel,
          style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
        ),
        CustomText(
          text: weekdayName(context, today.gregorian),
          translate: false,
          style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondry),
        ),
        verticalSpace(2.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: CustomText(
            text: formatHijriDate(context, today.hijri),
            translate: false,
            style: getBoldStyle(
              context: context,
              fontSize: 21.sp,
              color: ColorsManager.white,
              fontFamily: FontManager.heading,
            ),
          ),
        ),
        verticalSpace(2.h),
        CustomText(
          text: formatGregorianDate(context, today.gregorian),
          translate: false,
          style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.mutedOnDark),
        ),
        if (today.occasion != null) ...[
          verticalSpace(8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: ColorsManager.goldOverlay,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: ColorsManager.goldBorder, width: 0.8),
            ),
            child: CustomText(
              text: today.occasion!.nameKey,
              style: getSemiBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.secondry),
            ),
          ),
        ],
      ],
    );
  }
}
