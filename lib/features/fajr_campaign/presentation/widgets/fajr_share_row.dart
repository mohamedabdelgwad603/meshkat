import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/share_text.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_share_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_share_sheet.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Two buttons: share the streak image, and invite a friend with both store links.
class FajrShareRow extends StatelessWidget {
  final int streak;

  // Creates the row for the given streak.
  const FajrShareRow({super.key, required this.streak});

  // Builds the buttons.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _button(
            context,
            icon: AppIcons.image,
            label: TextManager.fajrShareProgress,
            onTap: (_) => showFajrShareSheet(
              context,
              fileName: 'mishkat_fajr_streak',
              text: TextManager.fajrShareProgressText.tr(
                context: context,
                args: [localizedDigits(context, streak), EndPoints.appStoreUrl, EndPoints.googlePlayUrl],
              ),
              child: FajrShareCard(streak: streak),
            ),
          ),
        ),
        horizontalSpace(10.w),
        Expanded(
          child: _button(
            context,
            icon: AppIcons.invite,
            label: TextManager.fajrInviteFriend,
            onTap: (buttonContext) => shareText(
              buttonContext,
              TextManager.fajrInviteText.tr(context: context, args: [EndPoints.appStoreUrl, EndPoints.googlePlayUrl]),
            ),
          ),
        ),
      ],
    );
  }

  // Builds one outlined button that passes its own context for the share sheet's anchor.
  Widget _button(BuildContext context,
      {required IconData icon, required String label, required void Function(BuildContext) onTap}) {
    return Builder(
      builder: (buttonContext) => OutlinedButton.icon(
        onPressed: () => onTap(buttonContext),
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, 48.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          side: const BorderSide(color: ColorsManager.goldBorder),
          backgroundColor: ColorsManager.whiteOverlay,
        ),
        icon: Icon(icon, size: 18.r, color: ColorsManager.secondry),
        label: CustomText(
            text: label,
            maxLines: 1,
            style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.white)),
      ),
    );
  }
}
