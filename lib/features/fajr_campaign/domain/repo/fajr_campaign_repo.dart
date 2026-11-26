import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_message_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_notification_texts_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_status_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';

// Contract for the Fajr campaign: its notifications, alarm and the prayed-days tracking, all on the device.
abstract class FajrCampaignRepo {
  // Returns the saved settings.
  FajrSettingsModel getSettings();

  // Saves the settings and reschedules every campaign notification.
  Future<Either<Failure, FajrSettingsModel>> saveSettings(FajrSettingsModel settings);

  // Saves translated notification texts and reschedules so new notifications use them.
  Future<Either<Failure, Unit>> saveTexts(FajrNotificationTextsModel texts);

  // Cancels every campaign notification and alarm, then schedules the enabled ones for the coming days.
  Future<Either<Failure, int>> sync();

  // Returns what the platform currently allows.
  Future<Either<Failure, FajrStatusModel>> getStatus();

  // Asks for notification permission and returns whether it was granted.
  Future<bool> requestNotificationPermission();

  // Opens the screen where Android exact alarms are allowed and returns whether they are.
  Future<bool> requestExactAlarms();

  // Asks for AlarmKit permission on iOS 26 and later and returns whether it was granted.
  Future<bool> requestAlarmKitPermission();

  // Opens the app's page in the system settings.
  Future<void> openSystemSettings();

  // Reschedules the alarm once, five minutes from now, unless it was already snoozed.
  Future<Either<Failure, Unit>> snooze(String? payload);

  // Turns on the Fajr alarm from the bedtime reminder's button and schedules it.
  Future<Either<Failure, Unit>> enableAlarmFromReminder();

  // Silences the ringing alarm with the given notification id.
  Future<void> stopAlarm(int id);

  // Lets the alarm screen show over the lock screen while it is open.
  Future<void> showOverLockScreen(bool enabled);

  // Returns the prayed days and the challenge.
  FajrTrackingModel getTracking();

  // Marks or unmarks Fajr as prayed on the given date and returns the new tracking.
  Future<Either<Failure, FajrTrackingModel>> setPrayed(DateTime date, bool prayed);

  // Starts the 40-day challenge on the given date, replacing any running one.
  Future<Either<Failure, FajrTrackingModel>> startChallenge(DateTime date);

  // Returns today's date at the prayer-times location, the day a Fajr belongs to.
  DateTime today();

  // Returns the bundled verses and hadiths about Fajr.
  Future<Either<Failure, FajrMessagesModel>> getMessages();
}
