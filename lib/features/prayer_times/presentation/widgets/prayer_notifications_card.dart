import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_banner.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_chips.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_moment_switches.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_switch_tile.dart';

// Prayer notifications with sound on the prayer times page: a warning when the system blocks or delays them, one switch for all, the timing and one switch per time.
class PrayerNotificationsCard extends StatelessWidget {
  // Creates the card.
  const PrayerNotificationsCard({super.key});

  // Builds the card from the shared notifications state, once it is loaded.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FajrNotificationsCubit, FajrNotificationsState>(
      builder: (context, state) {
        if (state is! FajrNotificationsSuccess) return const SizedBox.shrink();
        final cubit = FajrNotificationsCubit.get(context);
        final data = state.data;
        final settings = data.settings;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!data.status.notificationsEnabled && settings.prayerNotifications.isNotEmpty) ...[
              FajrBanner(
                icon: AppIcons.bellOff,
                message: TextManager.fajrNotificationsBlocked,
                actionLabel: TextManager.openDeviceSettings,
                onAction: cubit.openSystemSettings,
              ),
              verticalSpace(12.h),
            ],
            if (!data.status.isIos && !data.status.exactAlarmsAllowed && settings.prayerNotifications.isNotEmpty) ...[
              FajrBanner(
                icon: AppIcons.alarm,
                message: TextManager.prayerExactAlarmWarning,
                actionLabel: TextManager.fajrAllowExact,
                onAction: cubit.allowExactAlarms,
              ),
              verticalSpace(12.h),
            ],
            FajrPatternCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FajrSwitchTile(
                    title: TextManager.fajrPrayerNotificationsTitle,
                    hint: TextManager.fajrPrayerNotificationsHint,
                    bold: true,
                    value: settings.prayerNotifications.length == PrayerMoment.values.length,
                    onChanged: (v) =>
                        cubit.update(settings.copyWith(prayerNotifications: v ? PrayerMoment.values.toSet() : {})),
                  ),
                  Divider(height: 24.h, color: ColorsManager.greyLight),
                  if (settings.prayerNotifications.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: CustomText(
                        text: TextManager.fajrPrayerLeadLabel,
                        style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey),
                      ),
                    ),
                    FajrChips<int>(
                      options: FajrSettingsModel.prayerLeadOptions,
                      selected: settings.prayerLeadMinutes,
                      label: (m) => m == 0
                          ? TextManager.fajrPrayerAtTime.tr(context: context)
                          : TextManager.fajrPrayerLeadBefore.tr(context: context, args: [localizedDigits(context, m)]),
                      onSelected: (m) => cubit.update(settings.copyWith(prayerLeadMinutes: m)),
                    ),
                    verticalSpace(12.h),
                  ],
                  FajrMomentSwitches(
                    selected: settings.prayerNotifications,
                    alarmEnabled: settings.masterEnabled && settings.alarmEnabled,
                    onChanged: (s) => cubit.update(settings.copyWith(prayerNotifications: s)),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
