import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/widgets/feature_card_frame.dart';
import 'package:mishkat/core/utills/widgets/feature_icon_badge.dart';
import 'package:mishkat/features/mutashabihat/presentation/widgets/mutashabihat_card_painter.dart';

// Home card that opens the list of every similar phrase, over twin gold stars on deep green.
class MutashabihatHomeCard extends StatelessWidget {
  // Creates the card.
  const MutashabihatHomeCard({super.key});

  // Builds the badge, title and description over the painted background, leaving room for the stars.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: FeatureCardFrame(
        onTap: () => context.pushNamed(PageName.mutashabihatBrowse),
        background: MutashabihatCardPainter(textDirection: Directionality.of(context)),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              const FeatureIconBadge(icon: AppIcons.compare),
              horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomText(
                      text: TextManager.mutashabihatHomeTitle,
                      style: getBoldStyle(context: context, fontSize: 15.sp, color: ColorsManager.white),
                    ),
                    verticalSpace(2.h),
                    CustomText(
                      text: TextManager.mutashabihatHomeBody,
                      maxLines: 2,
                      style: getRegularStyle(
                        context: context,
                        fontSize: 12.sp,
                        color: ColorsManager.mutedOnDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              horizontalSpace(84.w),
            ],
          ),
        ),
      ),
    );
  }
}
