import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/round_icon_button.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// A prayer name with minus and plus buttons around its adjustment in minutes.
class PrayerAdjustmentRow extends StatelessWidget {
  final String nameKey;
  final int minutes;
  final ValueChanged<int> onChanged;

  // Creates the row.
  const PrayerAdjustmentRow({super.key, required this.nameKey, required this.minutes, required this.onChanged});

  // Builds the row, disabling a button at either limit.
  @override
  Widget build(BuildContext context) {
    const limit = PrayerSettingsModel.maxAdjustment;
    final label = minutes > 0 ? '+$minutes' : '$minutes';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(child: CustomText(text: nameKey, style: getSemiBoldStyle(context: context, fontSize: 14.sp))),
          RoundIconButton(
            icon: AppIcons.minus,
            semanticLabel: nameKey,
            size: 34,
            iconSize: 18,
            backgroundColor: ColorsManager.primaryLight,
            onPressed: minutes > -limit ? () => onChanged(minutes - 1) : null,
          ),
          SizedBox(
            width: 44.w,
            child: CustomText(
              text: localizedDigits(context, label),
              translate: false,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.primaryText),
            ),
          ),
          RoundIconButton(
            icon: AppIcons.plus,
            semanticLabel: nameKey,
            size: 34,
            iconSize: 18,
            backgroundColor: ColorsManager.primaryLight,
            onPressed: minutes < limit ? () => onChanged(minutes + 1) : null,
          ),
        ],
      ),
    );
  }
}
