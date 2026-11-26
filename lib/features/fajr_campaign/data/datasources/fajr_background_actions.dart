import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/alarm_kit_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_campaign_local_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_schedule_planner.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/lock_screen_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/repo_imp/fajr_campaign_repo_imp.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/prayer_times/data/datasources/cities_local_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/device_location_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_calculator_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_local_data_source.dart';
import 'package:mishkat/features/prayer_times/data/repo_imp/prayer_times_repo_imp.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Handles a notification action button tapped while the app is not running: snooze, or turn on the Fajr alarm.
@pragma('vm:entry-point')
Future<void> fajrNotificationBackgroundHandler(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final notifications = LocalNotificationsService();
  await notifications.init();
  final cache = CacheHelper(await SharedPreferences.getInstance());
  final repo = FajrCampaignRepoImp(
    FajrCampaignLocalDataSourceImp(cache),
    notifications,
    AlarmKitDataSourceImp(),
    LockScreenDataSourceImp(),
    PrayerTimesRepoImp(
      PrayerTimesLocalDataSourceImp(cache),
      DeviceLocationDataSourceImp(),
      CitiesLocalDataSourceImp(),
      PrayerTimesCalculatorDataSourceImp(),
    ),
    FajrSchedulePlanner(),
  );
  await runFajrNotificationAction(repo, response.actionId, response.payload);
}

// Runs the action of a Fajr-campaign notification button, in the background or while the app is open.
Future<void> runFajrNotificationAction(FajrCampaignRepo repo, String? actionId, String? payload) async {
  if (actionId == LocalNotificationsService.snoozeAction) {
    await repo.snooze(payload);
  } else if (actionId == LocalNotificationsService.enableFajrAlarmAction) {
    await repo.enableAlarmFromReminder();
  }
}
