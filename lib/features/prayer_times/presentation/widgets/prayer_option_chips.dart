import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Wrapping row of pills for picking one option, each labelled with a translation key.
class PrayerOptionChips<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T option) labelKey;
  final ValueChanged<T> onSelected;

  // Creates the pills.
  const PrayerOptionChips({
    super.key,
    required this.options,
    required this.selected,
    required this.labelKey,
    required this.onSelected,
  });

  // Builds the pills, the selected one filled.
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final option in options)
          InkWell(
            onTap: () => onSelected(option),
            borderRadius: BorderRadius.circular(16.r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: option == selected ? ColorsManager.primary : ColorsManager.greyBackground,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: option == selected ? ColorsManager.primary : ColorsManager.greyLight),
              ),
              child: CustomText(
                text: labelKey(option),
                style: getSemiBoldStyle(
                  context: context,
                  fontSize: 13.sp,
                  color: option == selected ? ColorsManager.white : ColorsManager.darkLight,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
