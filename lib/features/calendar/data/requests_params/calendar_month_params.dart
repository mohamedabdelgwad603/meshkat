// The two calendars the month grid can follow.
enum CalendarMode { hijri, gregorian }

// Which month to build and on which weekday the grid's weeks start.
class CalendarMonthParams {
  final CalendarMode mode;
  final int year;
  final int month;
  final int weekStart;

  // Creates the params; weekStart uses DateTime weekday numbers (6 = Saturday, 7 = Sunday).
  const CalendarMonthParams({required this.mode, required this.year, required this.month, required this.weekStart});

  // Serializes the params.
  Map<String, dynamic> toJson() => {'mode': mode.name, 'year': year, 'month': month, 'weekStart': weekStart};
}
