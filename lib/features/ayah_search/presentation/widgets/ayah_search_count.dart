import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';

// How many ayahs contain the searched words.
class AyahSearchCount extends StatelessWidget {
  final int count;

  // Creates the count line.
  const AyahSearchCount({super.key, required this.count});

  // Builds the count line.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 4.h, 24.w, 10.h),
      child: CustomText(
        text: TextManager.ayahSearchCount,
        args: [localizedDigits(context, count)],
        style: getMediumStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey),
      ),
    );
  }
}
