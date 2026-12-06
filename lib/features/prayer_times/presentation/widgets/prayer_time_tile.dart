import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_labels.dart';

// One row of today's list, highlighted when it is the next prayer; sunrise is shown muted.
class PrayerTimeTile extends StatelessWidget {
  final String nameKey;
  final DateTime time;
  final PrayerTimesData data;
  final DailyPrayer? prayer;

  // Creates the row; leave prayer null for sunrise.
  const PrayerTimeTile({super.key, required this.nameKey, required this.time, required this.data, this.prayer});

  // Builds the row.
  @override
  Widget build(BuildContext context) {
    final (next, nextTime) = data.nextPrayer(DateTime.now());
    final isNext = prayer != null && prayer == next && nextTime == time;
    final isSunrise = prayer == null;
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isNext ? ColorsManager.goldOverlay : ColorsManager.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: isNext ? ColorsManager.secondry : ColorsManager.greyLight, width: isNext ? 1.4 : 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomText(
              text: nameKey,
              style: (isNext ? getBoldStyle : getSemiBoldStyle)(
                context: context,
                fontSize: 15.sp,
                color: isSunrise ? ColorsManager.grey : (isNext ? ColorsManager.secondryDark : ColorsManager.onSurface),
              ),
            ),
          ),
          CustomText(
            text: formatPrayerTime(context, time),
            translate: false,
            style: getSemiBoldStyle(
              context: context,
              fontSize: 15.sp,
              color: isSunrise ? ColorsManager.grey : ColorsManager.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
