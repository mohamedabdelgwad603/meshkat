import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';

// This month's count with a small calendar where prayed days are gold and the rest stay neutral.
class FajrMonthCard extends StatelessWidget {
  final FajrTrackingData data;

  // Creates the card for the given tracking data.
  const FajrMonthCard({super.key, required this.data});

  // Builds the month title, the count, the encouragement and the heatmap.
  @override
  Widget build(BuildContext context) {
    final today = data.today;
    final (prayed, elapsed) = data.tracking.monthStats(today);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final leading = DateTime(today.year, today.month, 1).weekday % 7;
    return FajrPatternCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            text: DateFormat.yMMMM(context.locale.languageCode).format(today),
            translate: false,
            style: getBoldStyle(context: context, fontSize: 15.sp),
          ),
          verticalSpace(4.h),
          CustomText(
            text: TextManager.fajrMonthStats,
            args: [localizedDigits(context, prayed), localizedDigits(context, elapsed)],
            style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondryDark),
          ),
          verticalSpace(12.h),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6.h,
            crossAxisSpacing: 6.w,
            children: [
              for (var i = 0; i < leading; i++) const SizedBox.shrink(),
              for (var d = 1; d <= daysInMonth; d++) _day(context, DateTime(today.year, today.month, d)),
            ],
          ),
          verticalSpace(8.h),
          CustomText(
              text: TextManager.fajrMonthEncourage,
              style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey)),
        ],
      ),
    );
  }

  // Builds one day cell: gold when prayed, faded when still ahead.
  Widget _day(BuildContext context, DateTime date) {
    final prayed = data.tracking.isPrayed(date);
    final future = date.isAfter(data.today);
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: prayed ? ColorsManager.secondry : (future ? ColorsManager.greyBackground : ColorsManager.track),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: CustomText(
        text: localizedDigits(context, date.day),
        translate: false,
        style: getMediumStyle(
          context: context,
          fontSize: 11.sp,
          color: prayed ? ColorsManager.primaryText : (future ? ColorsManager.mutedOnDark : ColorsManager.darkLight),
        ),
      ),
    );
  }
}
