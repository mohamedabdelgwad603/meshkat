import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_certificate_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_share_sheet.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// 40-day challenge: forty circles that fill as days are marked, a gentle note for missed days and the certificate.
class FajrChallengeCard extends StatelessWidget {
  final FajrTrackingData data;

  // Creates the card for the given tracking data.
  const FajrChallengeCard({super.key, required this.data});

  // Builds the card for the challenge's current stage.
  @override
  Widget build(BuildContext context) {
    final tracking = data.tracking;
    final cubit = FajrTrackingCubit.get(context);
    final days = tracking.challengeDays();
    final started = tracking.challengeStart != null;
    final completed = tracking.challengeCompleted;
    final ended = started && !completed && tracking.challengeDayOf(data.today) == null;
    return FajrPatternCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(AppIcons.trophy, size: 22.r, color: ColorsManager.secondryDark),
              horizontalSpace(8.w),
              Expanded(
                  child: CustomText(
                      text: TextManager.fajrChallengeTitle, style: getBoldStyle(context: context, fontSize: 15.sp))),
              if (started)
                CustomText(
                  text: TextManager.fajrChallengeProgress,
                  args: [localizedDigits(context, tracking.challengeDone)],
                  style: getSemiBoldStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondryDark),
                ),
            ],
          ),
          verticalSpace(6.h),
          if (!started)
            CustomText(
                text: TextManager.fajrChallengeIntro,
                style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey))
          else ...[
            verticalSpace(6.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (var i = 0; i < FajrTrackingModel.challengeLength; i++)
                  Container(
                    width: 24.r,
                    height: 24.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: days[i] ? ColorsManager.secondry : ColorsManager.track,
                      border: tracking.challengeDayOf(data.today) == i + 1
                          ? Border.all(color: ColorsManager.primary, width: 2)
                          : null,
                    ),
                  ),
              ],
            ),
            verticalSpace(10.h),
            if (completed)
              CustomText(
                  text: TextManager.fajrChallengeDone,
                  style: getBoldStyle(context: context, fontSize: 14.sp, color: ColorsManager.green))
            else if (ended)
              CustomText(
                  text: TextManager.fajrChallengeEnded,
                  style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.grey))
            else if (tracking.missedChallengeDay(data.today))
              CustomText(
                  text: TextManager.fajrChallengeMissed,
                  style: getRegularStyle(context: context, fontSize: 13.sp, color: ColorsManager.secondryDark)),
          ],
          verticalSpace(12.h),
          if (completed)
            FilledButton.icon(
              onPressed: () => showFajrShareSheet(
                context,
                fileName: 'mishkat_fajr_certificate',
                text: TextManager.fajrShareCertificateText.tr(
                  context: context,
                  args: [EndPoints.appStoreUrl, EndPoints.googlePlayUrl],
                ),
                child: const FajrCertificateCard(),
              ),
              style: FilledButton.styleFrom(backgroundColor: ColorsManager.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r))),
              icon: Icon(AppIcons.medal, size: 18.r, color: ColorsManager.secondry),
              label: CustomText(
                  text: TextManager.fajrShareCertificate,
                  style: getBoldStyle(context: context, color: ColorsManager.white)),
            ),
          if (!started || completed || ended)
            TextButton(
              onPressed: cubit.startChallenge,
              child: CustomText(
                text: started ? TextManager.fajrChallengeRestart : TextManager.fajrChallengeStart,
                style: getSemiBoldStyle(context: context, color: ColorsManager.primary),
              ),
            ),
        ],
      ),
    );
  }
}
