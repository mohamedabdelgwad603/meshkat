import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/data/requests_params/hijri_offset_params.dart';
import 'package:mishkat/features/calendar/domain/repo/calendar_repo.dart';

// Local implementation of CalendarRepo.
class CalendarRepoImp implements CalendarRepo {
  final CalendarLocalDataSource _local;

  // Creates the repository with its data source.
  CalendarRepoImp(this._local);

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

  // Saves the Hijri adjustment in days.
  @override
  Future<Either<Failure, void>> saveHijriOffset(HijriOffsetParams params) =>
      safeExecute(request: () => _local.saveHijriOffset(params));
}
