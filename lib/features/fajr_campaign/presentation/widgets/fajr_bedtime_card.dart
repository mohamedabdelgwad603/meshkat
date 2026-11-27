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
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_chips.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_switch_tile.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Bedtime reminder card: on/off, after Isha or a fixed time, and the offset or the clock time.
class FajrBedtimeCard extends StatelessWidget {
  final FajrSettingsModel settings;

  // Creates the card.
  const FajrBedtimeCard({super.key, required this.settings});

  // Builds the card.
  @override
  Widget build(BuildContext context) {
    final cubit = FajrNotificationsCubit.get(context);
    final enabled = settings.masterEnabled && settings.bedtimeEnabled;
    return FajrPatternCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FajrSwitchTile(
            title: TextManager.fajrBedtimeTitle,
            hint: TextManager.fajrBedtimeHint,
            bold: true,
            value: settings.bedtimeEnabled,
            onChanged: settings.masterEnabled ? (v) => cubit.update(settings.copyWith(bedtimeEnabled: v)) : null,
          ),
          if (enabled) ...[
            Divider(height: 24.h, color: ColorsManager.greyLight),
            FajrChips<BedtimeMode>(
              options: BedtimeMode.values,
              selected: settings.bedtimeMode,
              label: (m) =>
                  (m == BedtimeMode.afterIsha ? TextManager.fajrBedtimeAfterIsha : TextManager.fajrBedtimeFixed)
                      .tr(context: context),
              onSelected: (m) => cubit.update(settings.copyWith(bedtimeMode: m)),
            ),
            verticalSpace(12.h),
            if (settings.bedtimeMode == BedtimeMode.afterIsha) ...[
              CustomText(
                text: TextManager.fajrBedtimeOffset,
                style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey),
              ),
              verticalSpace(8.h),
              FajrChips<int>(
                options: FajrSettingsModel.bedtimeOffsetOptions,
                selected: settings.bedtimeOffsetMinutes,
                label: (m) => TextManager.fajrMinutesShort.tr(context: context, args: [localizedDigits(context, m)]),
                onSelected: (m) => cubit.update(settings.copyWith(bedtimeOffsetMinutes: m)),
              ),
            ] else
              OutlinedButton.icon(
                onPressed: () => _pickTime(context),
                style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)), minimumSize: Size(0, 44.h)),
                icon: Icon(AppIcons.clock, size: 18.r, color: ColorsManager.primary),
                label: CustomText(
                  text: TextManager.fajrBedtimeAt,
                  args: [formatPrayerTime(context, DateTime(2026, 1, 1, settings.bedtimeHour, settings.bedtimeMinute))],
                  style: getSemiBoldStyle(context: context, color: ColorsManager.primary),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // Opens the system time picker and saves the chosen bedtime.
  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: settings.bedtimeHour, minute: settings.bedtimeMinute),
    );
    if (picked == null || !context.mounted) return;
    FajrNotificationsCubit.get(context)
        .update(settings.copyWith(bedtimeHour: picked.hour, bedtimeMinute: picked.minute));
  }
}
