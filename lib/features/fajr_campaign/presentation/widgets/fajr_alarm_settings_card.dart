import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_banner.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_chips.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_switch_tile.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Fajr alarm card: on/off, timing, tone, vibration, snooze, auto-stop and the platform notes.
class FajrAlarmSettingsCard extends StatelessWidget {
  final FajrNotificationsData data;

  // Creates the card.
  const FajrAlarmSettingsCard({super.key, required this.data});

  // Builds the card, disabling the options while the alarm is off.
  @override
  Widget build(BuildContext context) {
    final cubit = FajrNotificationsCubit.get(context);
    final settings = data.settings;
    final status = data.status;
    final enabled = settings.masterEnabled && settings.alarmEnabled;
    // Saves a change to the alarm settings.
    void update(FajrSettingsModel next) => cubit.update(next);
    String minutes(int m) => localizedDigits(context, m);
    return FajrPatternCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FajrSwitchTile(
            title: TextManager.fajrAlarmTitle,
            hint: TextManager.fajrAlarmHint,
            bold: true,
            value: settings.alarmEnabled,
            onChanged: settings.masterEnabled ? (v) => update(settings.copyWith(alarmEnabled: v)) : null,
          ),
          if (enabled) ...[
            if (status.isIos) ...[
              verticalSpace(10.h),
              FajrBanner(
                icon: AppIcons.info,
                warning: data.alarmKitDenied,
                message: !status.alarmKitAvailable
                    ? TextManager.fajrIosOldNote
                    : (data.alarmKitDenied ? TextManager.fajrAlarmKitDenied : TextManager.fajrAlarmKitNote),
                actionLabel: data.alarmKitDenied ? TextManager.openDeviceSettings : null,
                onAction: data.alarmKitDenied ? cubit.openSystemSettings : null,
              ),
            ],
            if (!status.isIos && !status.exactAlarmsAllowed) ...[
              verticalSpace(10.h),
              FajrBanner(
                icon: AppIcons.alarm,
                message: TextManager.fajrExactAlarmWarning,
                actionLabel: TextManager.fajrAllowExact,
                onAction: cubit.allowExactAlarms,
              ),
            ],
            Divider(height: 24.h, color: ColorsManager.greyLight),
            _label(context, TextManager.fajrAlarmWhen),
            FajrChips<int>(
              options: FajrSettingsModel.minutesBeforeOptions,
              selected: settings.alarmMinutesBefore,
              label: (m) => m == 0
                  ? TextManager.fajrAtTime.tr(context: context)
                  : TextManager.fajrMinutesBefore.tr(context: context, args: [minutes(m)]),
              onSelected: (m) => update(settings.copyWith(alarmMinutesBefore: m)),
            ),
            verticalSpace(14.h),
            _label(context, TextManager.fajrAlarmSound),
            FajrChips<AlarmSound>(
              options: AlarmSound.values,
              selected: settings.sound,
              label: (s) => (s == AlarmSound.gentle ? TextManager.fajrSoundGentle : TextManager.fajrSoundClassic)
                  .tr(context: context),
              onSelected: (s) => update(settings.copyWith(sound: s)),
            ),
            verticalSpace(8.h),
            FajrSwitchTile(
              title: TextManager.fajrVibrate,
              value: settings.vibrate,
              onChanged: (v) => update(settings.copyWith(vibrate: v)),
            ),
            if (!status.alarmKitAvailable)
              FajrSwitchTile(
                title: TextManager.fajrSnooze,
                value: settings.snoozeEnabled,
                onChanged: (v) => update(settings.copyWith(snoozeEnabled: v)),
              ),
            if (!status.isIos) ...[
              verticalSpace(8.h),
              _label(context, TextManager.fajrAutoStop),
              FajrChips<int>(
                options: FajrSettingsModel.autoStopOptions,
                selected: settings.autoStopMinutes,
                label: (m) => TextManager.fajrMinutesShort.tr(context: context, args: [minutes(m)]),
                onSelected: (m) => update(settings.copyWith(autoStopMinutes: m)),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // Builds a small section label.
  Widget _label(BuildContext context, String key) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child:
            CustomText(text: key, style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey)),
      );
}
