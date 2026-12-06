import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';

// One language: its own name, its English name, a note when the interface stays in English, and a check when chosen.
class LanguageTile extends StatelessWidget {
  final AppLanguageModel language;
  final bool selected;
  final VoidCallback onTap;

  // Creates the tile.
  const LanguageTile({super.key, required this.language, required this.selected, required this.onTap});

  // Builds the bordered row.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ColorsManager.goldOverlay : ColorsManager.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: selected ? ColorsManager.secondry : ColorsManager.greyLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: language.nativeName,
                      translate: false,
                      textDirection: language.rtl ? TextDirection.rtl : TextDirection.ltr,
                      style: getSemiBoldStyle(context: context, fontSize: 16.sp),
                    ),
                    if (language.englishName != language.nativeName) ...[
                      verticalSpace(2.h),
                      CustomText(
                        text: language.englishName,
                        translate: false,
                        style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
                      ),
                    ],
                    if (!language.hasInterface) ...[
                      verticalSpace(2.h),
                      CustomText(
                        text: TextManager.languageEnglishInterface,
                        style: getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.secondryDark),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected) Icon(AppIcons.checkCircle, size: 22.r, color: ColorsManager.primaryText),
            ],
          ),
        ),
      ),
    );
  }
}
