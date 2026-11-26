import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';

// One day of the month grid: the day in the shown calendar, the other calendar's day below, today filled green, occasions in gold.
class CalendarDayCell extends StatelessWidget {
  final CalendarDayModel day;
  final CalendarMode mode;

  // Creates the cell.
  const CalendarDayCell({super.key, required this.day, required this.mode});

  // Builds the two numbers inside a rounded square.
  @override
  Widget build(BuildContext context) {
    final hijriFirst = mode == CalendarMode.hijri;
    final main = hijriFirst ? day.hijri.day : day.gregorian.day;
    final other = hijriFirst ? day.gregorian.day : day.hijri.day;
    final occasion = day.occasion != null;
    final Color background = day.isToday
        ? ColorsManager.primary
        : occasion
            ? ColorsManager.goldOverlay
            : ColorsManager.transparent;
    return Container(
      margin: EdgeInsets.all(2.r),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
        border: occasion && !day.isToday ? Border.all(color: ColorsManager.goldBorder, width: 0.8) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomText(
            text: localizedDigits(context, main),
            translate: false,
            style: getBoldStyle(
              context: context,
              fontSize: 15.sp,
              color: day.isToday ? ColorsManager.white : ColorsManager.onSurface,
            ),
          ),
          CustomText(
            text: localizedDigits(context, other),
            translate: false,
            style: getRegularStyle(
              context: context,
              fontSize: 10.sp,
              color: day.isToday ? ColorsManager.secondry : ColorsManager.grey,
            ),
          ),
        ],
      ),
    );
  }
}
