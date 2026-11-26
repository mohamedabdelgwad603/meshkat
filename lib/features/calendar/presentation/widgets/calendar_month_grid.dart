import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_day_cell.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';

// Weekday names over a seven-column grid of the month's days, with empty cells before the first day.
class CalendarMonthGrid extends StatelessWidget {
  final CalendarMonthModel month;
  final int weekStart;

  // Creates the grid; weekStart uses DateTime weekday numbers.
  const CalendarMonthGrid({super.key, required this.month, required this.weekStart});

  // Builds the weekday row and the day cells.
  @override
  Widget build(BuildContext context) {
    final cells = month.leadingBlanks + month.days.length;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: CustomText(
                  text: weekdayShortKey((weekStart - 1 + i) % 7 + 1),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: getMediumStyle(context: context, fontSize: 11.sp, color: ColorsManager.secondryDark),
                ),
              ),
          ],
        ),
        verticalSpace(6.h),
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 0.86),
          itemCount: cells,
          itemBuilder: (_, i) => i < month.leadingBlanks
              ? const SizedBox.shrink()
              : CalendarDayCell(day: month.days[i - month.leadingBlanks], mode: month.mode),
        ),
      ],
    );
  }
}
