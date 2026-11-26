import 'package:equatable/equatable.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';

// Base state of the calendar screen.
abstract class CalendarState extends Equatable {
  // Creates the base state.
  const CalendarState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The calendar has not loaded yet.
class CalendarInitial extends CalendarState {
  // Creates the initial state.
  const CalendarInitial();
}

// The calendar is loading.
class CalendarLoading extends CalendarState {
  // Creates the loading state.
  const CalendarLoading();
}

// The shown month, today's dates and the Hijri adjustment are available.
class CalendarSuccess extends CalendarState {
  final CalendarMonthModel month;
  final CalendarDayModel today;
  final int hijriOffset;

  // Creates the success state.
  const CalendarSuccess({required this.month, required this.today, required this.hijriOffset});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [month, today, hijriOffset];
}

// The calendar failed to load; message is a translation key.
class CalendarError extends CalendarState {
  final String message;

  // Creates the error state.
  const CalendarError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
