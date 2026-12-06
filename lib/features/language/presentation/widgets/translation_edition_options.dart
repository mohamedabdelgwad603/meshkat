import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';

// The translations available in the current language, each with its QuranEnc title and description, one of them chosen.
class TranslationEditionOptions extends StatelessWidget {
  final List<TranslationEditionModel> editions;
  final String? selectedKey;
  final ValueChanged<String> onSelected;

  // Creates the options.
  const TranslationEditionOptions(
      {super.key, required this.editions, required this.selectedKey, required this.onSelected});

  // Builds one tappable row per translation.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final e in editions)
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: InkWell(
              onTap: () => onSelected(e.key),
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: e.key == selectedKey ? ColorsManager.goldOverlay : ColorsManager.transparent,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: e.key == selectedKey ? ColorsManager.secondry : ColorsManager.greyLight),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: e.title,
                            translate: false,
                            style: getSemiBoldStyle(context: context, fontSize: 13.sp),
                          ),
                          verticalSpace(2.h),
                          CustomText(
                            text: e.description,
                            translate: false,
                            maxLines: 3,
                            style: getRegularStyle(
                                context: context, fontSize: 11.sp, color: ColorsManager.grey, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    if (e.key == selectedKey) ...[
                      horizontalSpace(8.w),
                      Icon(AppIcons.checkCircle, size: 20.r, color: ColorsManager.primaryText),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
