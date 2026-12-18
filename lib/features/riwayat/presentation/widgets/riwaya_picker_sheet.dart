import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';

// Opens a sheet to read the mushaf in Hafs, Warsh or Qalun; current is null for Hafs, and onPick gets null for Hafs.
Future<void> showRiwayaPickerSheet(
  BuildContext context, {
  required Riwaya? current,
  required void Function(Riwaya? riwaya) onPick,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: ColorsManager.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
    builder: (sheetContext) {
      // Closes the sheet and reports the picked reading unless it is already shown.
      void pick(Riwaya? riwaya) {
        sheetContext.pop();
        if (riwaya != current) onPick(riwaya);
      }

      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomText(text: TextManager.riwayaTitle, style: getBoldStyle(context: context, fontSize: 18.sp)),
              verticalSpace(8.h),
              _RiwayaOption(label: TextManager.riwayaHafs, selected: current == null, onTap: () => pick(null)),
              for (final riwaya in Riwaya.values)
                _RiwayaOption(
                  label: riwaya.label,
                  selected: current == riwaya,
                  onTap: () => pick(riwaya),
                ),
              verticalSpace(10.h),
              CustomText(
                text: TextManager.riwayaReadingOnly,
                style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey, height: 1.5),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// One reading in the picker, with a check mark on the one being read.
class _RiwayaOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  // Creates the option.
  const _RiwayaOption({required this.label, required this.selected, required this.onTap});

  // Builds the tappable row.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
        child: Row(
          children: [
            Expanded(
              child: CustomText(
                text: label,
                style: getSemiBoldStyle(
                  context: context,
                  fontSize: 15.sp,
                  color: selected ? ColorsManager.primaryText : null,
                ),
              ),
            ),
            if (selected) Icon(AppIcons.checkCircle, color: ColorsManager.primaryText, size: 22.r),
          ],
        ),
      ),
    );
  }
}
