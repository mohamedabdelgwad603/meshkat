import 'package:equatable/equatable.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';

// Base state of the home card with today's date.
abstract class TodayDateState extends Equatable {
  // Creates the base state.
  const TodayDateState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Today's date has not loaded yet.
class TodayDateInitial extends TodayDateState {
  // Creates the initial state.
  const TodayDateInitial();
}

// Today's date is loading.
class TodayDateLoading extends TodayDateState {
  // Creates the loading state.
  const TodayDateLoading();
}

// Today's Gregorian and Hijri dates are available.
class TodayDateSuccess extends TodayDateState {
  final CalendarDayModel today;

  // Creates the success state.
  const TodayDateSuccess(this.today);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [today];
}

// Today's date failed to load; message is a translation key.
class TodayDateError extends TodayDateState {
  final String message;

  // Creates the error state.
  const TodayDateError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
