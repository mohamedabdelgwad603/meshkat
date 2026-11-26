import 'package:mishkat/features/calendar/data/models/hijri_date_model.dart';

// The bundled Umm al-Qura table and the conversions between Gregorian and Hijri dates built on it.
class UmmAlQuraTableModel {
  final int firstYear;
  final DateTime firstDay;
  final List<int> lengths;
  final List<int> _starts;

  // Creates the table; starts holds each month's first day as a day number.
  UmmAlQuraTableModel({required this.firstYear, required this.firstDay, required this.lengths})
      : _starts = _cumulative(_dayNumber(firstDay), lengths);

  // Parses the table from the bundled JSON.
  factory UmmAlQuraTableModel.fromJson(Map<String, dynamic> json) => UmmAlQuraTableModel(
        firstYear: json['firstYear'] as int,
        firstDay: DateTime.parse(json['firstDay'] as String),
        lengths: [for (final l in json['lengths'] as List<dynamic>) l as int],
      );

  // Builds a small placeholder table for Skeletonizer loading states.
  factory UmmAlQuraTableModel.dummy() =>
      UmmAlQuraTableModel(firstYear: 1448, firstDay: DateTime.utc(2026, 6, 16), lengths: const [30, 29]);

  // The last Hijri year the table covers.
  int get lastYear => firstYear + lengths.length ~/ 12 - 1;

  // Tells whether the Gregorian date falls inside the table.
  bool covers(DateTime date) {
    final n = _dayNumber(date);
    return n >= _starts.first && n < _starts.last;
  }

  // Tells whether the Hijri month is inside the table; month 0 and 13 mean the neighbouring years' months.
  bool coversMonth(int year, int month) {
    final i = _index(year, month);
    return i >= 0 && i < lengths.length;
  }

  // Converts a Gregorian date to its Hijri date.
  HijriDateModel toHijri(DateTime date) {
    final n = _dayNumber(date);
    if (!covers(date)) throw RangeError('Date outside the Umm al-Qura table');
    var low = 0;
    var high = lengths.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (_starts[mid] <= n) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return HijriDateModel(year: firstYear + low ~/ 12, month: low % 12 + 1, day: n - _starts[low] + 1);
  }

  // Returns the Gregorian date of the first day of a Hijri month.
  DateTime monthStart(int year, int month) {
    if (!coversMonth(year, month)) throw RangeError('Month outside the Umm al-Qura table');
    return DateTime.utc(1970).add(Duration(days: _starts[_index(year, month)]));
  }

  // Returns the number of days in a Hijri month.
  int monthLength(int year, int month) {
    if (!coversMonth(year, month)) throw RangeError('Month outside the Umm al-Qura table');
    return lengths[_index(year, month)];
  }

  // Returns the position of a Hijri month in the table.
  int _index(int year, int month) => (year - firstYear) * 12 + month - 1;

  // Returns the number of days from 1 January 1970 to the given calendar date, ignoring time and time zone.
  static int _dayNumber(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(1970)).inDays;

  // Returns every month's first day number, plus the day after the last month.
  static List<int> _cumulative(int first, List<int> lengths) {
    final starts = <int>[first];
    for (final l in lengths) {
      starts.add(starts.last + l);
    }
    return starts;
  }
}
