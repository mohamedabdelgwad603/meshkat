import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_sheet.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Row with the place the times are for, its timezone when picked by hand, and a change button.
class PrayerLocationCard extends StatelessWidget {
  final PrayerLocationModel location;

  // Creates the card for the given location.
  const PrayerLocationCard({super.key, required this.location});

  // Builds the card.
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Material(
      color: ColorsManager.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18.r),
        side: const BorderSide(color: ColorsManager.greyLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showPrayerLocationSheet(context),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(
                location.isManual ? AppIcons.city : AppIcons.myLocation,
                size: 22.r,
                color: ColorsManager.secondryDark,
              ),
              horizontalSpace(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: location.displayName(isArabic),
                      translate: false,
                      maxLines: 1,
                      style: getSemiBoldStyle(context: context, fontSize: 15.sp),
                    ),
                    if (location.isManual)
                      CustomText(
                        text: TextManager.prayerTimezoneNote,
                        args: [location.timezone!],
                        maxLines: 1,
                        style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.grey),
                      ),
                  ],
                ),
              ),
              CustomText(
                text: TextManager.changeLocation,
                style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
