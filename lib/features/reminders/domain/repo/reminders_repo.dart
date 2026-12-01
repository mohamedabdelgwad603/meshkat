import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/reminders/data/requests_params/app_notifications_params.dart';
import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';

// Contract for the daily reminder notifications and the app-notifications switch.
abstract class RemindersRepo {
  // Schedules every daily reminder with the given texts, unless the app's notifications are off.
  Future<Either<Failure, Unit>> scheduleDailyReminders(ScheduleRemindersParams params);

  // Returns whether the app's notifications are on.
  Future<Either<Failure, bool>> getEnabled();

  // Turns the app's notifications on or off and returns whether the device allows notifications.
  Future<Either<Failure, bool>> setEnabled(AppNotificationsParams params);

  // Returns whether the device allows this app's notifications, without asking.
  Future<Either<Failure, bool>> areAllowed();

  // Opens this app's notification settings on the device.
  Future<Either<Failure, void>> openSettings();
}
