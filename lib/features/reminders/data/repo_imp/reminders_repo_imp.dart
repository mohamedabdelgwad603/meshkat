import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/reminders/data/datasources/reminders_local_data_source.dart';
import 'package:mishkat/features/reminders/data/requests_params/app_notifications_params.dart';
import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';
import 'package:mishkat/features/reminders/domain/repo/reminders_repo.dart';

// Local implementation of RemindersRepo.
class RemindersRepoImp implements RemindersRepo {
  final RemindersLocalDataSource _local;

  // Creates the repository with its local data source.
  RemindersRepoImp(this._local);

  // Schedules every daily reminder with the given texts, unless the app's notifications are off.
  @override
  Future<Either<Failure, Unit>> scheduleDailyReminders(ScheduleRemindersParams params) =>
      safeExecute(request: () async {
        await _local.scheduleDailyReminders(params);
        return unit;
      });

  // Returns whether the app's notifications are on.
  @override
  Future<Either<Failure, bool>> getEnabled() => safeExecute(request: _local.getEnabled);

  // Turns the app's notifications on or off and returns whether the device allows notifications.
  @override
  Future<Either<Failure, bool>> setEnabled(AppNotificationsParams params) =>
      safeExecute(request: () => _local.setEnabled(params));

  // Returns whether the device allows this app's notifications, without asking.
  @override
  Future<Either<Failure, bool>> areAllowed() => safeExecute(request: _local.areAllowed);

  // Opens this app's notification settings on the device.
  @override
  Future<Either<Failure, void>> openSettings() => safeExecute(request: _local.openSettings);
}
