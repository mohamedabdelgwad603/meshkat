import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_morning_sheet.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// «صليت الفجر» for today, and a smaller button for a forgotten yesterday; marking today opens the morning message.
class FajrMarkButtons extends StatelessWidget {
  final FajrTrackingData data;

  // Creates the buttons for the given tracking data.
  const FajrMarkButtons({super.key, required this.data});

  // Builds the buttons.
  @override
  Widget build(BuildContext context) {
    final cubit = FajrTrackingCubit.get(context);
    final today = data.tracking.isPrayed(data.today);
    final yesterday = data.tracking.isPrayed(data.yesterday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () async {
            final marked = await cubit.setToday(!today);
            if (marked && context.mounted) showFajrMorningSheet(context);
          },
          style: FilledButton.styleFrom(
            backgroundColor: today ? ColorsManager.green : ColorsManager.secondry,
            minimumSize: Size(0, 54.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          ),
          icon: Icon(today ? AppIcons.checkCircle : AppIcons.sunrise, size: 22.r, color: ColorsManager.white),
          label: CustomText(
            text: today ? TextManager.fajrPrayedTodayDone : TextManager.fajrPrayedToday,
            style: getBoldStyle(context: context, fontSize: 16.sp, color: ColorsManager.white),
          ),
        ),
        verticalSpace(4.h),
        TextButton(
          onPressed: () => cubit.setYesterday(!yesterday),
          child: CustomText(
            text: yesterday ? TextManager.fajrYesterdayMarked : TextManager.fajrMarkYesterday,
            style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondry),
          ),
        ),
      ],
    );
  }
}
