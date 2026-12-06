import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/app_logo.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_store_qr_row.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Certificate image for completing the 40-day challenge, in the app's cream and gold, with scannable store links.
class FajrCertificateCard extends StatelessWidget {
  // Creates the certificate.
  const FajrCertificateCard({super.key});

  // Builds the certificate with today's date.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320.r,
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(color: ColorsManager.primary, borderRadius: BorderRadius.circular(24.r)),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        decoration: BoxDecoration(
          color: ColorsManager.surface,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: ColorsManager.secondry, width: 2),
        ),
        child: CustomPaint(
          painter: const StarLatticePainter(opacity: 0.08, cell: 38),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: 56.r),
              verticalSpace(10.h),
              CustomText(
                text: TextManager.fajrCertificateTitle,
                style: getBoldStyle(
                    context: context, fontSize: 20.sp, color: ColorsManager.primaryText, fontFamily: FontManager.heading),
              ),
              verticalSpace(6.h),
              Icon(AppIcons.medal, size: 44.r, color: ColorsManager.secondry),
              verticalSpace(6.h),
              CustomText(
                text: TextManager.fajrCertificateBody,
                textAlign: TextAlign.center,
                style: getSemiBoldStyle(context: context, fontSize: 15.sp, height: 1.6),
              ),
              verticalSpace(10.h),
              CustomText(
                text: DateFormat.yMMMMd(context.locale.languageCode).format(DateTime.now()),
                translate: false,
                style: getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.grey),
              ),
              verticalSpace(14.h),
              const FajrStoreQrRow(onDark: false),
            ],
          ),
        ),
      ),
    );
  }
}
