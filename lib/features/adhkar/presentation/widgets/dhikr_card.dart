import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/presentation/widgets/dhikr_card_background.dart';

// Card with one dhikr, how many times to say it and its source, over the decorated background of its set.
class DhikrCard extends StatelessWidget {
  final DhikrModel dhikr;
  final AdhkarKind kind;

  // Creates the card for a dhikr of the given set.
  const DhikrCard({super.key, required this.dhikr, required this.kind});

  // Builds the card.
  @override
  Widget build(BuildContext context) {
    return DhikrCardBackground(
      kind: kind,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.r, 20.r, 16.r, 16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomText(
              text: dhikr.text,
              translate: false,
              textDirection: TextDirection.rtl,
              style: getRegularStyle(context: context, fontSize: 16.sp, height: 1.9),
            ),
            verticalSpace(10.h),
            Row(
              children: [
                Expanded(
                  child: CustomText(
                    text: localizedDigits(context, dhikr.source),
                    translate: false,
                    style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration:
                      BoxDecoration(color: ColorsManager.goldOverlay, borderRadius: BorderRadius.circular(12.r)),
                  child: CustomText(
                    text: TextManager.adhkarCount,
                    args: [localizedDigits(context, dhikr.count)],
                    style: getSemiBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.secondryDark),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
