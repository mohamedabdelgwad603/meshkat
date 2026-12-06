import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/spacing.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/core/utills/widgets/state_message_view.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/next_prayer_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_card.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_location_prompt.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_notifications_card.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_time_tile.dart';
import 'package:mishkat/features/prayer_times/presentation/widgets/prayer_times_top_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:mishkat/core/utills/app_icons.dart';

// Prayer-times page: location, the next prayer with a countdown, today's list and the prayer notifications.
class PrayerTimesBody extends StatefulWidget {
  // Creates the body.
  const PrayerTimesBody({super.key});

  // Creates the body state.
  @override
  State<PrayerTimesBody> createState() => _PrayerTimesBodyState();
}

// Loads the prayer times and the notification status the first time the page opens.
class _PrayerTimesBodyState extends State<PrayerTimesBody> {
  // Asks the shared cubits to load.
  @override
  void initState() {
    super.initState();
    PrayerTimesCubit.get(context).load();
    FajrNotificationsCubit.get(context).load();
  }

  // Builds the page for the current state.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.greyBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
              buildWhen: (a, b) => (a is PrayerTimesSuccess) != (b is PrayerTimesSuccess),
              builder: (context, state) => PrayerTimesTopBar(
                title: TextManager.prayerTimesTitle,
                actionIcon: state is PrayerTimesSuccess ? AppIcons.sliders : null,
                actionLabel: TextManager.prayerSettingsTitle,
                onAction: () => context.pushNamed(PageName.prayerSettings),
              ),
            ),
            Expanded(
              child: BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
                builder: (context, state) {
                  if (state is PrayerTimesNeedsLocation) return PrayerLocationPrompt(message: state.message);
                  if (state is PrayerTimesError) {
                    return StateMessageView(message: state.message, onRetry: PrayerTimesCubit.get(context).refresh);
                  }
                  final data = state is PrayerTimesSuccess ? state.data : PrayerTimesData.dummy();
                  return Skeletonizer(
                    enabled: state is! PrayerTimesSuccess,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      children: [
                        PrayerLocationCard(location: data.location),
                        verticalSpace(12.h),
                        NextPrayerCard(data: data),
                        verticalSpace(16.h),
                        PrayerTimeTile(
                            nameKey: TextManager.prayerFajr,
                            time: data.today.fajr,
                            data: data,
                            prayer: DailyPrayer.fajr),
                        PrayerTimeTile(nameKey: TextManager.prayerSunrise, time: data.today.sunrise, data: data),
                        PrayerTimeTile(
                            nameKey: TextManager.prayerDhuhr,
                            time: data.today.dhuhr,
                            data: data,
                            prayer: DailyPrayer.dhuhr),
                        PrayerTimeTile(
                            nameKey: TextManager.prayerAsr, time: data.today.asr, data: data, prayer: DailyPrayer.asr),
                        PrayerTimeTile(
                            nameKey: TextManager.prayerMaghrib,
                            time: data.today.maghrib,
                            data: data,
                            prayer: DailyPrayer.maghrib),
                        PrayerTimeTile(
                            nameKey: TextManager.prayerIsha,
                            time: data.today.isha,
                            data: data,
                            prayer: DailyPrayer.isha),
                        if (state is PrayerTimesSuccess) ...[
                          verticalSpace(16.h),
                          const PrayerNotificationsCard(),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
