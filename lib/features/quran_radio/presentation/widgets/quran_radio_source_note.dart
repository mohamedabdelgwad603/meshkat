import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// Small note naming the broadcast's official source, its rights holder and how much data it uses.
class QuranRadioSourceNote extends StatelessWidget {
  // Creates the note.
  const QuranRadioSourceNote({super.key});

  // Builds the two lines of the note.
  @override
  Widget build(BuildContext context) {
    final style = getRegularStyle(context: context, fontSize: 11.sp, color: ColorsManager.mutedOnDark, height: 1.6);
    return Column(
      children: [
        CustomText(text: TextManager.radioSource, textAlign: TextAlign.center, style: style),
        verticalSpace(4.h),
        CustomText(text: TextManager.radioDataUsage, textAlign: TextAlign.center, style: style),
      ],
    );
  }
}
