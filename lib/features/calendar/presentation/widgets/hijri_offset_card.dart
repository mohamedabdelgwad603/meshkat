import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';

// Card that shifts the Hijri date by up to two days to match the local moon sighting.
class HijriOffsetCard extends StatelessWidget {
  final int offset;
  final ValueChanged<int> onChange;

  // Creates the card; onChange receives -1 or +1.
  const HijriOffsetCard({super.key, required this.offset, required this.onChange});

  // Builds the title, the hint and the minus, value and plus row.
  @override
  Widget build(BuildContext context) {
    const max = CalendarLocalDataSourceImp.maxOffset;
    return FajrPatternCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: TextManager.calendarOffsetTitle,
            style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primaryText),
          ),
          verticalSpace(4.h),
          CustomText(
            text: TextManager.calendarOffsetHint,
            style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey, height: 1.6),
          ),
          verticalSpace(12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Opacity(
                opacity: offset > -max ? 1 : 0.35,
                child: RoundIconButton(
                  icon: AppIcons.minus,
                  semanticLabel: TextManager.calendarOffsetTitle,
                  onPressed: offset > -max ? () => onChange(-1) : null,
                ),
              ),
              SizedBox(
                width: 120.w,
                child: CustomText(
                  text: offset == 0
                      ? TextManager.calendarOffsetNone
                      : offset > 0
                          ? TextManager.calendarOffsetPlus
                          : TextManager.calendarOffsetMinus,
                  args: offset == 0 ? null : [localizedDigits(context, offset.abs())],
                  textAlign: TextAlign.center,
                  style: getSemiBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.secondryDark),
                ),
              ),
              Opacity(
                opacity: offset < max ? 1 : 0.35,
                child: RoundIconButton(
                  icon: AppIcons.plus,
                  semanticLabel: TextManager.calendarOffsetTitle,
                  onPressed: offset < max ? () => onChange(1) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
