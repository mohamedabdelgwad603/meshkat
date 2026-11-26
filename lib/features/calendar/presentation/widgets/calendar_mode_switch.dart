import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';

// Pill-shaped switch between the Hijri and Gregorian month grids.
class CalendarModeSwitch extends StatelessWidget {
  final CalendarMode mode;
  final ValueChanged<CalendarMode> onChanged;

  // Creates the switch.
  const CalendarModeSwitch({super.key, required this.mode, required this.onChanged});

  // Builds the two segments on a soft track.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44.h,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(color: ColorsManager.track, borderRadius: BorderRadius.circular(22.r)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Segment(
            icon: AppIcons.moon,
            label: TextManager.calendarHijriTab,
            selected: mode == CalendarMode.hijri,
            onTap: () => onChanged(CalendarMode.hijri),
          ),
          _Segment(
            icon: AppIcons.sun,
            label: TextManager.calendarGregorianTab,
            selected: mode == CalendarMode.gregorian,
            onTap: () => onChanged(CalendarMode.gregorian),
          ),
        ],
      ),
    );
  }
}

// One segment of the switch, filled green when selected.
class _Segment extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  // Creates the segment.
  const _Segment({required this.icon, required this.label, required this.selected, required this.onTap});

  // Builds the icon and label inside an animated pill.
  @override
  Widget build(BuildContext context) {
    final color = selected ? ColorsManager.white : ColorsManager.darkLight;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: selected ? ColorsManager.primary : ColorsManager.transparent,
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16.r, color: color),
              horizontalSpace(6.w),
              CustomText(
                text: label,
                style: selected
                    ? getSemiBoldStyle(context: context, fontSize: 14.sp, color: color)
                    : getMediumStyle(context: context, fontSize: 14.sp, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
