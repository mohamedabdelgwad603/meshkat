import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/notification_requests.dart';
import 'package:mishkat/core/utills/extentions/build_context_extention.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/navigation/app_navigator.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/fajr_campaign/data/models/alarm_payload_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_notification_texts_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';

// Keeps the Fajr campaign scheduled: saves translated texts on language change, reschedules when prayer times change, and handles notification taps.
class FajrScheduleSync extends StatefulWidget {
  final Widget child;

  // Creates the sync widget around the app content.
  const FajrScheduleSync({super.key, required this.child});

  // Creates the sync state.
  @override
  State<FajrScheduleSync> createState() => _FajrScheduleSyncState();
}

// Remembers the language and place last scheduled for.
class _FajrScheduleSyncState extends State<FajrScheduleSync> {
  StreamSubscription<NotificationTap>? _taps;
  AppLifecycleListener? _lifecycle;
  Locale? _locale;

  // Loads the campaign, makes sure prayer times are ready for scheduling and listens for taps and resumes.
  @override
  void initState() {
    super.initState();
    final cubit = FajrNotificationsCubit.get(context);
    cubit.load();
    PrayerTimesCubit.get(context).load();
    _taps = getIt<LocalNotificationsService>().taps.listen(_onTap);
    _lifecycle = AppLifecycleListener(onResume: cubit.sync);
  }

  // Saves the notification texts in the new language whenever it changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale == _locale) return;
    _locale = locale;
    FajrNotificationsCubit.get(context).saveTexts(_texts());
  }

  // Stops listening.
  @override
  void dispose() {
    _taps?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  // Runs a tapped action button, or opens the alarm screen when an alarm notification itself was tapped.
  void _onTap(NotificationTap tap) {
    if (tap.actionId != null) {
      FajrNotificationsCubit.get(context).handleAction(tap.actionId, tap.payload);
      return;
    }
    if (AlarmPayloadModel.decode(tap.payload) == null) return;
    appNavigatorKey.currentContext?.pushNamed(PageName.fajrAlarm, arguments: tap.payload);
  }

  // Builds the notification texts in the current language.
  FajrNotificationTextsModel _texts() => FajrNotificationTextsModel(
        alarmTitle: TextManager.fajrNotifAlarmTitle.tr(context: context),
        alarmBody: TextManager.fajrNotifAlarmBody.tr(context: context),
        snoozeLabel: TextManager.fajrNotifSnooze.tr(context: context),
        stopLabel: TextManager.fajrNotifStop.tr(context: context),
        bedtimeTitle: TextManager.appName.tr(context: context),
        bedtimeBody: TextManager.fajrNotifBedtimeBody.tr(context: context),
        enableAlarmLabel: TextManager.fajrNotifEnableAlarm.tr(context: context),
        prayerTitle: TextManager.fajrNotifPrayer.tr(context: context, args: ['{}']),
        prayerNames: {for (final p in PrayerMoment.values) p: p.nameKey.tr(context: context)},
        sunriseTitle: TextManager.fajrNotifSunriseTitle.tr(context: context),
        sunriseBody: TextManager.fajrNotifSunriseBody.tr(context: context),
        preTitle: TextManager.fajrNotifPreTitle.tr(context: context, args: ['{}']),
        preSunriseTitle: TextManager.fajrNotifPreSunrise.tr(context: context),
        preBodies: {
          for (final m in FajrSettingsModel.prayerLeadOptions.where((m) => m > 0))
            m: (m <= 10 ? TextManager.fajrNotifPreBodyFew : TextManager.fajrNotifPreBodyMany)
                .tr(context: context, args: [localizedDigits(context, m)]),
        },
        refreshTitle: TextManager.appName.tr(context: context),
        refreshBody: TextManager.fajrNotifRefresh.tr(context: context),
      );

  // Reschedules whenever the prayer-times place or settings change.
  @override
  Widget build(BuildContext context) {
    return BlocListener<PrayerTimesCubit, PrayerTimesState>(
      listenWhen: (a, b) =>
          b is PrayerTimesSuccess &&
          (a is! PrayerTimesSuccess || a.data.location != b.data.location || a.data.settings != b.data.settings),
      listener: (context, _) => FajrNotificationsCubit.get(context).sync(),
      child: widget.child,
    );
  }
}
