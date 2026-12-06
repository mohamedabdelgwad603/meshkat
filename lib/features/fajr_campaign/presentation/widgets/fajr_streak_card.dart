import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_next_fajr_countdown.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_sheet.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Hero over the dawn sky: the current streak, the longest one, the countdown to Fajr and the alarm switch.
class FajrStreakCard extends StatelessWidget {
  final FajrTrackingData data;

  // Creates the card for the given tracking data.
  const FajrStreakCard({super.key, required this.data});

  // Builds the card.
  @override
  Widget build(BuildContext context) {
    final streak = data.tracking.currentStreak(data.today);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
      child: Column(
        children: [
          CustomText(
            text: streak == 0 ? TextManager.fajrStreakZero : TextManager.fajrStreak,
            args: streak == 0 ? null : [localizedDigits(context, streak)],
            textAlign: TextAlign.center,
            style: getBoldStyle(
              context: context,
              fontSize: 24.sp,
              color: ColorsManager.secondry,
              fontFamily: FontManager.heading,
            ),
          ),
          verticalSpace(4.h),
          CustomText(
            text: TextManager.fajrLongestStreak,
            args: [localizedDigits(context, data.tracking.longestStreak)],
            style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
          ),
          verticalSpace(12.h),
          FajrNextFajrCountdown(style: getSemiBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.white)),
          verticalSpace(10.h),
          const FajrAlarmToggleChip(),
        ],
      ),
    );
  }
}

// Pill showing whether the Fajr alarm is on, turning it on or off when tapped and asking for a location if none is set.
class FajrAlarmToggleChip extends StatelessWidget {
  // Creates the chip.
  const FajrAlarmToggleChip({super.key});

  // Builds the chip from the notification settings.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FajrNotificationsCubit, FajrNotificationsState>(
      builder: (context, state) {
        if (state is! FajrNotificationsSuccess) return const SizedBox.shrink();
        final settings = state.data.settings;
        final on = settings.masterEnabled && settings.alarmEnabled;
        return InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () {
            FajrNotificationsCubit.get(context).update(
              settings.copyWith(masterEnabled: on ? settings.masterEnabled : true, alarmEnabled: !on),
            );
            if (!on && !state.data.status.hasLocation) showPrayerLocationSheet(context);
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: on ? ColorsManager.secondry : ColorsManager.whiteOverlay,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(on ? AppIcons.alarmFilled : AppIcons.alarm,
                    size: 18.r, color: on ? ColorsManager.primaryText : ColorsManager.white),
                horizontalSpace(6.w),
                CustomText(
                  text: on ? TextManager.fajrAlarmOn : TextManager.fajrAlarmOff,
                  style: getSemiBoldStyle(
                      context: context, fontSize: 13.sp, color: on ? ColorsManager.primaryText : ColorsManager.white),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
