import 'package:equatable/equatable.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';

// One month of the calendar laid out for a week grid.
class CalendarMonthModel extends Equatable {
  final CalendarMode mode;
  final int year;
  final int month;
  final List<CalendarDayModel> days;
  final int leadingBlanks;
  final bool canGoBack;
  final bool canGoForward;

  // Creates the month; leadingBlanks is how many empty cells come before the first day.
  const CalendarMonthModel({
    required this.mode,
    required this.year,
    required this.month,
    required this.days,
    required this.leadingBlanks,
    required this.canGoBack,
    required this.canGoForward,
  });

  // Builds a placeholder month for Skeletonizer loading states.
  factory CalendarMonthModel.dummy() => CalendarMonthModel(
        mode: CalendarMode.hijri,
        year: 1448,
        month: 1,
        days: List.generate(30, (_) => CalendarDayModel.dummy()),
        leadingBlanks: 0,
        canGoBack: false,
        canGoForward: false,
      );

  // Parses the month from JSON.
  factory CalendarMonthModel.fromJson(Map<String, dynamic> json) => CalendarMonthModel(
        mode: CalendarMode.values.byName(json['mode'] as String),
        year: json['year'] as int,
        month: json['month'] as int,
        days: [for (final d in json['days'] as List<dynamic>) CalendarDayModel.fromJson(d as Map<String, dynamic>)],
        leadingBlanks: json['leadingBlanks'] as int,
        canGoBack: json['canGoBack'] as bool,
        canGoForward: json['canGoForward'] as bool,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [mode, year, month, days, leadingBlanks, canGoBack, canGoForward];
}
