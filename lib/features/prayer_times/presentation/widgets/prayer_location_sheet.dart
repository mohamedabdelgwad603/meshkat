import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_actions.dart';
import 'package:mishkat/features/settings/presentation/widgets/settings_link_tile.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Opens a sheet to switch between the device position and a city picked by hand.
Future<void> showPrayerLocationSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: ColorsManager.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsLinkTile(
              icon: AppIcons.myLocation,
              title: TextManager.useMyLocation,
              onTap: () {
                sheetContext.pop();
                useDeviceLocation(context);
              },
            ),
            Divider(height: 16.h, color: ColorsManager.greyLight),
            SettingsLinkTile(
              icon: AppIcons.city,
              title: TextManager.chooseCity,
              onTap: () {
                sheetContext.pop();
                pickCity(context);
              },
            ),
            verticalSpace(10.h),
            CustomText(
              text: TextManager.locationPrivacyNote,
              style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}
