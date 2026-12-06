import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_actions.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// First-run view asking for a location, with the privacy note and the reason a previous attempt failed.
class PrayerLocationPrompt extends StatelessWidget {
  final String? message;

  // Creates the view with an optional failure message key.
  const PrayerLocationPrompt({super.key, this.message});

  // Builds the icon, title, buttons and note.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 80.r,
                height: 80.r,
                decoration: BoxDecoration(color: ColorsManager.primaryLight, shape: BoxShape.circle),
                child: Icon(AppIcons.mosque, size: 40.r, color: ColorsManager.primaryText),
              ),
            ),
            verticalSpace(16.h),
            CustomText(
              text: TextManager.locationNeededTitle,
              textAlign: TextAlign.center,
              style: getBoldStyle(
                context: context,
                fontSize: 18.sp,
                color: ColorsManager.primaryText,
                fontFamily: FontManager.heading,
              ),
            ),
            if (message != null) ...[
              verticalSpace(10.h),
              CustomText(
                text: message!,
                textAlign: TextAlign.center,
                style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.red, height: 1.5),
              ),
              if (message == TextManager.locationDenied || message == TextManager.locationServiceOff)
                TextButton(
                  onPressed: PrayerTimesCubit.get(context).enableLocation,
                  child: CustomText(
                    text: message == TextManager.locationDenied
                        ? TextManager.openDeviceSettings
                        : TextManager.turnOnLocation,
                    style: getSemiBoldStyle(context: context, color: ColorsManager.primaryText),
                  ),
                ),
            ],
            verticalSpace(20.h),
            FilledButton.icon(
              onPressed: () => useDeviceLocation(context),
              style: FilledButton.styleFrom(
                backgroundColor: ColorsManager.primary,
                minimumSize: Size(0, 52.h),
                shape: const StadiumBorder(),
              ),
              icon: Icon(AppIcons.myLocation, size: 20.r, color: ColorsManager.secondry),
              label: CustomText(
                text: TextManager.useMyLocation,
                style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.white),
              ),
            ),
            verticalSpace(10.h),
            OutlinedButton.icon(
              onPressed: () => pickCity(context),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(0, 52.h),
                shape: const StadiumBorder(),
                side: BorderSide(color: ColorsManager.primaryText),
              ),
              icon: Icon(AppIcons.city, size: 20.r, color: ColorsManager.primaryText),
              label: CustomText(
                text: TextManager.chooseCity,
                style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primaryText),
              ),
            ),
            verticalSpace(16.h),
            CustomText(
              text: TextManager.locationPrivacyNote,
              textAlign: TextAlign.center,
              style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
