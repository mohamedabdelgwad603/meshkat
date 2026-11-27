import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/config/themes/font_manager.dart';
import 'package:mishkat/config/themes/text_styles.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/ornaments.dart';
import 'package:mishkat/core/utills/widgets/custom_text.dart';
import 'package:mishkat/core/utills/app_icons.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_dawn_painter.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_morning_sheet.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_next_fajr_countdown.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_streak_card.dart';

// Home card «مبادرة الفجر»: countdown to Fajr, the streak, and quick buttons to mark today and switch the alarm.
class FajrHomeCard extends StatefulWidget {
  // Creates the card.
  const FajrHomeCard({super.key});

  // Creates the card state.
  @override
  State<FajrHomeCard> createState() => _FajrHomeCardState();
}

// Loads the tracking the first time the card shows.
class _FajrHomeCardState extends State<FajrHomeCard> {
  // Loads the tracking against today's date.
  @override
  void initState() {
    super.initState();
    FajrTrackingCubit.get(context).load();
  }

  // Builds the card over a small dawn scene, the mosque on the side away from the text.
  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: CustomPaint(
        foregroundPainter: IlluminatedFramePainter(color: ColorsManager.goldBorder, radius: 10.r),
        child: Material(
          color: ColorsManager.nightSky,
          borderRadius: BorderRadius.circular(10.r),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      painter: FajrDawnPainter(
                        skyline: 0.98,
                        showMoon: false,
                        mosqueScale: 0.42,
                        mosqueX: isRtl ? 0.16 : 0.84,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => context.pushNamed(PageName.fajrCampaign),
                  child: Padding(
                    padding: EdgeInsets.all(16.r),
                    child: BlocBuilder<FajrTrackingCubit, FajrTrackingState>(
                      builder: (context, state) {
                        final data = state is FajrTrackingSuccess ? state.data : FajrTrackingData.dummy();
                        final streak = data.tracking.currentStreak(data.today);
                        final prayedToday = data.tracking.isPrayed(data.today);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(AppIcons.sunrise, size: 24.r, color: ColorsManager.secondry),
                                horizontalSpace(8.w),
                                Expanded(
                                  child: CustomText(
                                    text: TextManager.fajrCampaignTitle,
                                    style: getBoldStyle(
                                        context: context,
                                        fontSize: 17.sp,
                                        color: ColorsManager.white,
                                        fontFamily: FontManager.heading),
                                  ),
                                ),
                                CustomText(
                                  text: streak == 0 ? TextManager.fajrStreakZero : TextManager.fajrStreak,
                                  args: streak == 0 ? null : [localizedDigits(context, streak)],
                                  style: getSemiBoldStyle(
                                      context: context, fontSize: 12.sp, color: ColorsManager.secondry),
                                ),
                              ],
                            ),
                            verticalSpace(4.h),
                            CustomText(
                              text: TextManager.fajrCampaignSubtitle,
                              style:
                                  getRegularStyle(context: context, fontSize: 12.sp, color: ColorsManager.mutedOnDark),
                            ),
                            verticalSpace(6.h),
                            FajrNextFajrCountdown(
                                style: getMediumStyle(
                                    context: context, fontSize: 13.sp, color: ColorsManager.mutedOnDark)),
                            const _AlarmBlockedNote(),
                            verticalSpace(12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    onPressed: prayedToday
                                        ? null
                                        : () async {
                                            final marked = await FajrTrackingCubit.get(context).setToday(true);
                                            if (marked && context.mounted) showFajrMorningSheet(context);
                                          },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ColorsManager.secondry,
                                      disabledBackgroundColor: ColorsManager.whiteOverlay,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                                    ),
                                    child: CustomText(
                                      text: prayedToday ? TextManager.fajrPrayedTodayDone : TextManager.fajrPrayedToday,
                                      maxLines: 1,
                                      style: getBoldStyle(
                                        context: context,
                                        fontSize: 13.sp,
                                        color: prayedToday ? ColorsManager.white : ColorsManager.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                horizontalSpace(8.w),
                                const FajrAlarmToggleChip(),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// One-line warning shown when the alarm is on but cannot ring yet, opening the campaign page to fix it.
class _AlarmBlockedNote extends StatelessWidget {
  // Creates the note.
  const _AlarmBlockedNote();

  // Builds the note, or nothing when the alarm can ring.
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FajrNotificationsCubit, FajrNotificationsState>(
      builder: (context, state) {
        if (state is! FajrNotificationsSuccess || !state.data.alarmBlocked) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Row(
            children: [
              Icon(AppIcons.warning, size: 16.r, color: ColorsManager.dawnGlow),
              horizontalSpace(6.w),
              Expanded(
                child: CustomText(
                  text: state.data.status.hasLocation
                      ? TextManager.fajrSetupNotifications
                      : TextManager.fajrAlarmNeedsLocation,
                  style: getSemiBoldStyle(context: context, fontSize: 12.sp, color: ColorsManager.dawnGlow),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
