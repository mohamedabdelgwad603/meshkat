import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_challenge_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_dawn_painter.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_mark_buttons.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_month_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_setup_checklist.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_share_row.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_streak_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:mishkat/features/settings/presentation/widgets/settings_link_tile.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Campaign page over a dawn mosque scene: streak in the sky, then mark buttons, challenge, month, sharing and links.
class FajrCampaignBody extends StatefulWidget {
  // Creates the body.
  const FajrCampaignBody({super.key});

  // Creates the body state.
  @override
  State<FajrCampaignBody> createState() => _FajrCampaignBodyState();
}

// Reloads the tracking against today's date whenever the page opens.
class _FajrCampaignBodyState extends State<FajrCampaignBody> {
  // Loads the tracking.
  @override
  void initState() {
    super.initState();
    FajrTrackingCubit.get(context).load();
  }

  // Share of the screen height where the mosque in the background stands.
  static const double _skyline = 0.44;

  // Builds the page over the dawn scene, with the streak in the sky and the cards starting on the ground.
  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ColorsManager.nightSky,
        body: FajrDawnBackground(
          skyline: _skyline,
          mosqueScale: 0.8,
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PrayerTimesTopBar(
                  title: TextManager.fajrCampaignTitle,
                  onDark: true,
                  actionIcon: AppIcons.bell,
                  actionLabel: TextManager.fajrNotificationsLink,
                  onAction: () => context.pushNamed(PageName.fajrNotifications),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final listTop = screen.height - constraints.maxHeight;
                      final heroHeight = FajrDawnBackground.groundTop(screen, _skyline) - listTop;
                      return BlocBuilder<FajrTrackingCubit, FajrTrackingState>(
                        builder: (context, state) {
                          if (state is FajrTrackingError) {
                            return StateMessageView(
                              message: state.message,
                              textColor: ColorsManager.white,
                              onRetry: FajrTrackingCubit.get(context).load,
                            );
                          }
                          if (state is! FajrTrackingSuccess) return const Center(child: CircularProgressIndicator());
                          final data = state.data;
                          return ListView(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                            children: [
                              SizedBox(
                                height: heroHeight,
                                child: Align(alignment: Alignment.topCenter, child: FajrStreakCard(data: data)),
                              ),
                              verticalSpace(14.h),
                              const FajrSetupChecklist(),
                              FajrMarkButtons(data: data),
                              verticalSpace(8.h),
                              FajrChallengeCard(data: data),
                              verticalSpace(12.h),
                              FajrMonthCard(data: data),
                              verticalSpace(12.h),
                              FajrShareRow(streak: data.tracking.currentStreak(data.today)),
                              verticalSpace(12.h),
                              FajrPatternCard(
                                child: Column(
                                  children: [
                                    SettingsLinkTile(
                                      icon: AppIcons.bell,
                                      title: TextManager.fajrNotificationsLink,
                                      onTap: () => context.pushNamed(PageName.fajrNotifications),
                                    ),
                                    Divider(height: 16.h, color: ColorsManager.greyLight),
                                    SettingsLinkTile(
                                      icon: AppIcons.mosque,
                                      title: TextManager.prayerTimesTitle,
                                      onTap: () => context.pushNamed(PageName.prayerTimes),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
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
