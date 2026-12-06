import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mishkat/features/calendar/data/datasources/ramadan_reminders_data_source.dart';
import 'package:mishkat/features/calendar/data/requests_params/ramadan_reminders_params.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/data/models/ramadan_countdown_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/data/requests_params/hijri_offset_params.dart';
import 'package:mishkat/features/calendar/domain/repo/calendar_repo.dart';

// Local implementation of CalendarRepo.
class CalendarRepoImp implements CalendarRepo {
  final CalendarLocalDataSource _local;
  final RamadanRemindersDataSource _reminders;

  // Creates the repository with its data sources.
  CalendarRepoImp(this._local, this._reminders);

  // Returns today's Gregorian and Hijri dates.
  @override
  Future<Either<Failure, CalendarDayModel>> getToday() => safeExecute(request: _local.getToday);

  // Returns the requested month laid out for a week grid.
  @override
  Future<Either<Failure, CalendarMonthModel>> getMonth(CalendarMonthParams params) =>
      safeExecute(request: () => _local.getMonth(params));

  // Returns the saved Hijri adjustment in days.
  @override
  Future<Either<Failure, int>> getHijriOffset() => safeExecute(request: _local.getHijriOffset);

  // Returns the days left until the coming Ramadan and whether its countdown shows today.
  @override
  Future<Either<Failure, RamadanCountdownModel>> getRamadanCountdown() =>
      safeExecute(request: _local.getRamadanCountdown);

  // Saves the Hijri adjustment in days.
  @override
  Future<Either<Failure, void>> saveHijriOffset(HijriOffsetParams params) =>
      safeExecute(request: () => _local.saveHijriOffset(params));

  // Schedules one notification a day with the days left until Ramadan, while its countdown shows.
  @override
  Future<Either<Failure, Unit>> scheduleRamadanReminders(RamadanRemindersParams params) =>
      safeExecute(request: () async {
        final days = await _local.getRamadanReminderDays(_reminders.daysAhead);
        await _reminders.schedule(days, params);
        return unit;
      });
}
