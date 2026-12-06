import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/presentation/widgets/calendar_labels.dart';

// Month title in the shown calendar, the matching months of the other calendar, and the previous and next arrows.
class CalendarMonthHeader extends StatelessWidget {
  final CalendarMonthModel month;
  final ValueChanged<int> onMove;

  // Creates the header; onMove receives -1 or +1.
  const CalendarMonthHeader({super.key, required this.month, required this.onMove});

  // Builds the arrows around the two title lines.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Opacity(
          opacity: month.canGoBack ? 1 : 0.35,
          child: RoundIconButton(
            icon: AppIcons.back,
            semanticLabel: TextManager.calendarPreviousMonth,
            onPressed: month.canGoBack ? () => onMove(-1) : null,
          ),
        ),
        Expanded(
          child: Column(
            children: [
              CustomText(
                text: _title(context),
                translate: false,
                textAlign: TextAlign.center,
                style: getBoldStyle(
                  context: context,
                  fontSize: 18.sp,
                  color: ColorsManager.primaryText,
                  fontFamily: FontManager.heading,
                ),
              ),
              CustomText(
                text: _otherCalendarSpan(context),
                translate: false,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
              ),
            ],
          ),
        ),
        Opacity(
          opacity: month.canGoForward ? 1 : 0.35,
          child: RoundIconButton(
            icon: AppIcons.forward,
            semanticLabel: TextManager.calendarNextMonth,
            onPressed: month.canGoForward ? () => onMove(1) : null,
          ),
        ),
      ],
    );
  }

  // Returns the shown month's name and year.
  String _title(BuildContext context) => month.mode == CalendarMode.hijri
      ? hijriMonthTitle(context, month.year, month.month)
      : gregorianMonthTitle(context, month.year, month.month);

  // Returns the other calendar's months that this month spans, such as «نوفمبر – ديسمبر ٢٠٢٦».
  String _otherCalendarSpan(BuildContext context) {
    final first = month.days.first;
    final last = month.days.last;
    if (month.mode == CalendarMode.hijri) {
      final a = gregorianMonthTitle(context, first.gregorian.year, first.gregorian.month);
      final b = gregorianMonthTitle(context, last.gregorian.year, last.gregorian.month);
      return a == b ? a : '$a – $b';
    }
    final a = hijriMonthTitle(context, first.hijri.year, first.hijri.month);
    final b = hijriMonthTitle(context, last.hijri.year, last.hijri.month);
    return a == b ? a : '$a – $b';
  }
}
