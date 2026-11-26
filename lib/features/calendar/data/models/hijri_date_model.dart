import 'package:equatable/equatable.dart';

// A date in the Hijri (Umm al-Qura) calendar.
class HijriDateModel extends Equatable {
  final int year;
  final int month;
  final int day;

  // Creates the date.
  const HijriDateModel({required this.year, required this.month, required this.day});

  // Builds a placeholder date for Skeletonizer loading states.
  factory HijriDateModel.dummy() => const HijriDateModel(year: 1448, month: 1, day: 1);

  // Parses the date from JSON.
  factory HijriDateModel.fromJson(Map<String, dynamic> json) =>
      HijriDateModel(year: json['year'] as int, month: json['month'] as int, day: json['day'] as int);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [year, month, day];
}
