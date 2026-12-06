import 'package:equatable/equatable.dart';

// Days left until the coming Ramadan, its first day in both calendars, and whether the home card shows now.
class RamadanCountdownModel extends Equatable {
  // Hijri month from which the countdown shows: Jumada al-Akhirah, three months before Ramadan.
  static const int firstShownMonth = 6;

  final int hijriYear;
  final DateTime firstDay;
  final int daysLeft;
  final bool visible;

  // Creates the countdown.
  const RamadanCountdownModel({
    required this.hijriYear,
    required this.firstDay,
    required this.daysLeft,
    required this.visible,
  });

  // Parses the countdown from JSON.
  factory RamadanCountdownModel.fromJson(Map<String, dynamic> json) => RamadanCountdownModel(
        hijriYear: json['hijriYear'] as int,
        firstDay: DateTime.parse(json['firstDay'] as String),
        daysLeft: json['daysLeft'] as int,
        visible: json['visible'] as bool,
      );

  // Builds a placeholder countdown for Skeletonizer loading states.
  factory RamadanCountdownModel.dummy() =>
      RamadanCountdownModel(hijriYear: 1448, firstDay: DateTime(2027, 2, 8), daysLeft: 60, visible: true);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [hijriYear, firstDay, daysLeft, visible];
}
