import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';

// The occasions that fall in the shown month, each with its Hijri and Gregorian dates.
class CalendarOccasionsList extends StatelessWidget {
  final List<CalendarDayModel> days;

  // Creates the list from the month's days; it shows nothing when no day has an occasion.
  const CalendarOccasionsList({super.key, required this.days});

  // Builds a card with one row per occasion.
  @override
  Widget build(BuildContext context) {
    final occasions = days.where((d) => d.occasion != null).toList();
    if (occasions.isEmpty) return const SizedBox.shrink();
    return FajrPatternCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: TextManager.calendarOccasionsTitle,
            style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primaryText),
          ),
          for (final day in occasions) ...[
            verticalSpace(10.h),
            Row(
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: const BoxDecoration(color: ColorsManager.secondry, shape: BoxShape.circle),
                ),
                horizontalSpace(10.w),
                Expanded(
                  child: CustomText(
                    text: day.occasion!.nameKey,
                    style: getSemiBoldStyle(context: context, fontSize: 14.sp),
                  ),
                ),
                CustomText(
                  text: '${formatHijriDate(context, day.hijri)}\n${formatGregorianDate(context, day.gregorian)}',
                  translate: false,
                  textAlign: TextAlign.end,
                  style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.grey, height: 1.5),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
