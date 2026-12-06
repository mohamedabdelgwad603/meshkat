import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Collapsed "Footnotes" row that opens the translator's footnotes of the ayah, unchanged.
class AyahTranslationFootnotes extends StatelessWidget {
  final String footnotes;
  final TextDirection direction;

  // Creates the footnotes section.
  const AyahTranslationFootnotes({super.key, required this.footnotes, required this.direction});

  // Builds the expandable section.
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: ColorsManager.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.only(bottom: 4.h),
        dense: true,
        title: CustomText(
          text: TextManager.translationFootnotes,
          style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.primaryText),
        ),
        children: [
          CustomText(
            text: footnotes.trim(),
            translate: false,
            textDirection: direction,
            style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.darkLight, height: 1.6),
          ),
        ],
      ),
    );
  }
}
