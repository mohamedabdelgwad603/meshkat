import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_adjustment_row.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_option_chips.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:mishkat/features/settings/presentation/widgets/settings_card.dart';

// Settings page: the Asr convention and per-prayer adjustments; the method and high-latitude rule stay automatic.
class PrayerSettingsBody extends StatelessWidget {
  // Creates the body.
  const PrayerSettingsBody({super.key});

  // Builds the cards from the current settings.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.greyBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PrayerTimesTopBar(title: TextManager.prayerSettingsTitle),
            Expanded(
              child: BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
                builder: (context, state) {
                  if (state is! PrayerTimesSuccess) return const SizedBox.shrink();
                  final data = state.data;
                  final settings = data.settings;
                  final cubit = PrayerTimesCubit.get(context);
                  return ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      _section(
                        context,
                        TextManager.asrMadhab,
                        null,
                        PrayerOptionChips<AsrMadhab>(
                          options: AsrMadhab.values,
                          selected: settings.madhab,
                          labelKey: (m) => m == AsrMadhab.hanafi ? TextManager.madhabHanafi : TextManager.madhabShafii,
                          onSelected: (m) => cubit.updateSettings(settings.copyWith(madhab: m)),
                        ),
                      ),
                      verticalSpace(12.h),
                      _section(
                        context,
                        TextManager.prayerAdjustments,
                        null,
                        Column(
                          children: [
                            for (final prayer in DailyPrayer.values)
                              PrayerAdjustmentRow(
                                nameKey: prayerNameKey(prayer),
                                minutes: settings.adjustmentOf(prayer),
                                onChanged: (m) => cubit.updateSettings(
                                  settings.copyWith(adjustments: {...settings.adjustments, prayer: m}),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Builds a titled card around a setting, with an optional explanation.
  Widget _section(BuildContext context, String title, String? hint, Widget child) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(text: title, style: getSemiBoldStyle(context: context, fontSize: 14.sp)),
          if (hint != null) ...[
            verticalSpace(2.h),
            CustomText(
                text: hint, style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey)),
          ],
          verticalSpace(10.h),
          child,
        ],
      ),
    );
  }
}
