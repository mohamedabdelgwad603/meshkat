import 'package:equatable/equatable.dart';
import 'package:mishkat/features/calendar/data/models/hijri_date_model.dart';
import 'package:mishkat/features/calendar/data/models/islamic_occasion.dart';

// One day shown on the calendar with both of its dates.
class CalendarDayModel extends Equatable {
  final DateTime gregorian;
  final HijriDateModel hijri;
  final bool isToday;
  final IslamicOccasion? occasion;

  // Creates the day.
  const CalendarDayModel({required this.gregorian, required this.hijri, required this.isToday, this.occasion});

  // Builds a placeholder day for Skeletonizer loading states.
  factory CalendarDayModel.dummy() =>
      CalendarDayModel(gregorian: DateTime(2026), hijri: HijriDateModel.dummy(), isToday: false);

  // Parses the day from JSON.
  factory CalendarDayModel.fromJson(Map<String, dynamic> json) => CalendarDayModel(
        gregorian: DateTime.parse(json['gregorian'] as String),
        hijri: HijriDateModel.fromJson(json['hijri'] as Map<String, dynamic>),
        isToday: json['isToday'] as bool? ?? false,
        occasion: IslamicOccasion.values.asNameMap()[json['occasion']],
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [gregorian, hijri, isToday, occasion];
}
