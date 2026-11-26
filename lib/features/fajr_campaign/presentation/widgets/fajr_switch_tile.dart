import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// A titled switch with an optional explanation under the title.
class FajrSwitchTile extends StatelessWidget {
  final String title;
  final String? hint;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool bold;

  // Creates the tile; a null callback shows the switch disabled.
  const FajrSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.hint,
    this.bold = false,
  });

  // Builds the row.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomText(
                text: title,
                style: (bold ? getBoldStyle : getSemiBoldStyle)(
                  context: context,
                  fontSize: bold ? 15.sp : 14.sp,
                  color: onChanged == null ? ColorsManager.grey : ColorsManager.onSurface,
                ),
              ),
              if (hint != null) ...[
                verticalSpace(2.h),
                CustomText(
                  text: hint!,
                  style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey, height: 1.5),
                ),
              ],
            ],
          ),
        ),
        horizontalSpace(8.w),
        Switch.adaptive(value: value, activeTrackColor: ColorsManager.primary, onChanged: onChanged),
      ],
    );
  }
}
