import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Footer drawn inside shared images: an App Store code, the app name with a scan hint, and a Google Play code.
class FajrStoreQrRow extends StatelessWidget {
  final bool onDark;

  // Creates the footer; onDark switches the middle text to light colors.
  const FajrStoreQrRow({super.key, this.onDark = true});

  // Builds the two codes around the app name.
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const _StoreQr(url: EndPoints.appStoreUrl, label: TextManager.fajrQrAppStore),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomText(
                text: TextManager.appName,
                style: getBoldStyle(
                  context: context,
                  fontSize: 16.sp,
                  color: onDark ? ColorsManager.secondry : ColorsManager.secondryDark,
                  fontFamily: FontManager.heading,
                ),
              ),
              CustomText(
                text: TextManager.fajrQrHint,
                textAlign: TextAlign.center,
                style: getRegularStyle(
                  context: context,
                  fontSize: 10.sp,
                  color: onDark ? ColorsManager.mutedOnDark : ColorsManager.grey,
                ),
              ),
            ],
          ),
        ),
        const _StoreQr(url: EndPoints.googlePlayUrl, label: TextManager.fajrQrGooglePlay),
      ],
    );
  }
}

// One scannable store link on a white tile with the store name under it.
class _StoreQr extends StatelessWidget {
  final String url;
  final String label;

  // Creates the tile for the given store link.
  const _StoreQr({required this.url, required this.label});

  // Builds the code and its label.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(4.r, 4.r, 4.r, 2.r),
      decoration: BoxDecoration(color: ColorsManager.white, borderRadius: BorderRadius.circular(8.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          QrImageView(
            data: url,
            size: 56.r,
            padding: EdgeInsets.zero,
            eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: ColorsManager.brandDeep),
            dataModuleStyle:
                const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: ColorsManager.brandDeep),
          ),
          verticalSpace(2.h),
          CustomText(
            text: label,
            style: getSemiBoldStyle(context: context, fontSize: 8.sp, color: ColorsManager.primaryText),
          ),
        ],
      ),
    );
  }
}
