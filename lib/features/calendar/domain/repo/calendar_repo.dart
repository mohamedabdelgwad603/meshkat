import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/data/requests_params/hijri_offset_params.dart';

// Contract for the Hijri and Gregorian calendar.
abstract class CalendarRepo {
  // Returns today's Gregorian and Hijri dates.
  Future<Either<Failure, CalendarDayModel>> getToday();

  // Returns the requested month laid out for a week grid.
  Future<Either<Failure, CalendarMonthModel>> getMonth(CalendarMonthParams params);

  // Returns the saved Hijri adjustment in days.
  Future<Either<Failure, int>> getHijriOffset();

  // Saves the Hijri adjustment in days.
  Future<Either<Failure, void>> saveHijriOffset(HijriOffsetParams params);
}
