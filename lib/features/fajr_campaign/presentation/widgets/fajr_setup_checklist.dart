import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_sheet.dart';

// Lists what is still missing for the alarm and notifications to work — location, notification and alarm permissions — each with a button.
class FajrSetupChecklist extends StatelessWidget {
  // Creates the checklist.
  const FajrSetupChecklist({super.key});

  // Builds the missing steps, a short "all set" line once the alarm can ring, or nothing.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FajrNotificationsCubit, FajrNotificationsState>(
      builder: (context, state) {
        if (state is! FajrNotificationsSuccess) return const SizedBox.shrink();
        final data = state.data;
        final status = data.status;
        final settings = data.settings;
        final cubit = FajrNotificationsCubit.get(context);
        final alarmOn = settings.masterEnabled && settings.alarmEnabled;
        final steps = <Widget>[
          if (!status.hasLocation)
            _step(
              context,
              icon: AppIcons.pin,
              title: TextManager.fajrSetupLocation,
              hint: TextManager.fajrSetupLocationHint,
              action: TextManager.fajrSetupAllow,
              onTap: () => showPrayerLocationSheet(context),
            ),
          if (!status.notificationsEnabled)
            _step(
              context,
              icon: AppIcons.bell,
              title: TextManager.fajrSetupNotifications,
              hint: TextManager.fajrSetupNotificationsHint,
              action: data.notificationsAsked ? TextManager.fajrSetupOpenSettings : TextManager.fajrSetupAllow,
              onTap: cubit.allowNotifications,
            ),
          if (alarmOn && !status.isIos && !status.exactAlarmsAllowed)
            _step(
              context,
              icon: AppIcons.alarm,
              title: TextManager.fajrSetupExact,
              hint: TextManager.fajrSetupExactHint,
              action: TextManager.fajrSetupAllow,
              onTap: cubit.allowExactAlarms,
            ),
          if (alarmOn && status.alarmKitAvailable && data.alarmKitDenied)
            _step(
              context,
              icon: AppIcons.alarm,
              title: TextManager.fajrSetupAlarmKit,
              hint: TextManager.fajrSetupAlarmKitHint,
              action: TextManager.fajrSetupOpenSettings,
              onTap: cubit.allowAlarmKit,
            ),
        ];
        if (steps.isEmpty) {
          if (!alarmOn) return const SizedBox.shrink();
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AppIcons.checkCircle, size: 16.r, color: ColorsManager.secondry),
                horizontalSpace(6.w),
                Flexible(
                  child: CustomText(
                    text: TextManager.fajrSetupAllDone,
                    style: getMediumStyle(context: context, fontSize: 12.sp, color: ColorsManager.secondry),
                  ),
                ),
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: FajrPatternCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.warning, size: 20.r, color: ColorsManager.red),
                    horizontalSpace(8.w),
                    Expanded(
                      child: CustomText(
                        text: TextManager.fajrSetupTitle,
                        style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primary),
                      ),
                    ),
                  ],
                ),
                for (final step in steps) ...[verticalSpace(10.h), step],
              ],
            ),
          ),
        );
      },
    );
  }

  // Builds one missing step with its icon, explanation and action button.
  Widget _step(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String hint,
    required String action,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 8.w, 10.h),
      decoration: BoxDecoration(
        color: ColorsManager.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: ColorsManager.greyLight),
      ),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(color: ColorsManager.redLight, borderRadius: BorderRadius.circular(12.r)),
            child: Icon(icon, size: 20.r, color: ColorsManager.red),
          ),
          horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomText(text: title, style: getSemiBoldStyle(context: context, fontSize: 14.sp)),
                CustomText(
                  text: hint,
                  style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.grey, height: 1.5),
                ),
              ],
            ),
          ),
          horizontalSpace(6.w),
          FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: ColorsManager.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              minimumSize: Size(0, 36.h),
            ),
            child: CustomText(
                text: action, style: getBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.white)),
          ),
        ],
      ),
    );
  }
}
