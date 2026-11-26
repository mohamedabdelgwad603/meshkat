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
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_alarm_settings_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_banner.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_dawn_painter.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_bedtime_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_prayer_notifications_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_switch_tile.dart';
import 'package:mishkat/features/fajr_campaign/presentation/widgets/fajr_pattern_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Notification settings page over the dawn scene: system warnings, the master switch, then the alarm, bedtime and prayer cards.
class FajrNotificationsBody extends StatefulWidget {
  // Creates the body.
  const FajrNotificationsBody({super.key});

  // Creates the body state.
  @override
  State<FajrNotificationsBody> createState() => _FajrNotificationsBodyState();
}

// Refreshes the permission status when the page opens and when the app comes back from the settings.
class _FajrNotificationsBodyState extends State<FajrNotificationsBody> {
  AppLifecycleListener? _lifecycle;

  // Loads the status now and on every resume.
  @override
  void initState() {
    super.initState();
    final cubit = FajrNotificationsCubit.get(context);
    cubit.load();
    _lifecycle = AppLifecycleListener(onResume: cubit.load);
  }

  // Stops listening for resumes.
  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  // Builds the page for the current state.
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ColorsManager.nightSky,
        body: FajrDawnBackground(
          skyline: 0.2,
          mosqueScale: 0.55,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PrayerTimesTopBar(title: TextManager.fajrNotificationsTitle, onDark: true),
                Expanded(
                  child: BlocBuilder<FajrNotificationsCubit, FajrNotificationsState>(
                    builder: (context, state) {
                      final cubit = FajrNotificationsCubit.get(context);
                      if (state is FajrNotificationsError) {
                        return StateMessageView(message: state.message, onRetry: cubit.load);
                      }
                      if (state is! FajrNotificationsSuccess) return const Center(child: CircularProgressIndicator());
                      final data = state.data;
                      final settings = data.settings;
                      return ListView(
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                        children: [
                          if (!data.status.notificationsEnabled && settings.anyEnabled) ...[
                            FajrBanner(
                              icon: AppIcons.bellOff,
                              message: TextManager.fajrNotificationsBlocked,
                              actionLabel: TextManager.openDeviceSettings,
                              onAction: cubit.openSystemSettings,
                            ),
                            verticalSpace(12.h),
                          ],
                          if (!data.status.hasLocation) ...[
                            FajrBanner(
                              icon: AppIcons.pin,
                              message: TextManager.fajrNeedsLocation,
                              actionLabel: TextManager.fajrSetLocation,
                              onAction: () => context.pushNamed(PageName.prayerTimes),
                            ),
                            verticalSpace(12.h),
                          ],
                          FajrPatternCard(
                            child: FajrSwitchTile(
                              title: TextManager.fajrMasterSwitch,
                              hint: TextManager.fajrMasterHint,
                              bold: true,
                              value: settings.masterEnabled,
                              onChanged: (v) => cubit.update(settings.copyWith(masterEnabled: v)),
                            ),
                          ),
                          verticalSpace(12.h),
                          FajrAlarmSettingsCard(data: data),
                          verticalSpace(12.h),
                          FajrBedtimeCard(settings: settings),
                          verticalSpace(12.h),
                          FajrPrayerNotificationsCard(settings: settings),
                        ],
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
