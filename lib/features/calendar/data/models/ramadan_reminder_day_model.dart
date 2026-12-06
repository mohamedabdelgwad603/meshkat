import 'package:equatable/equatable.dart';

// One day that gets a Ramadan countdown notification, with the days left until Ramadan on it.
class RamadanReminderDayModel extends Equatable {
  final DateTime date;
  final int daysLeft;

  // Creates the day.
  const RamadanReminderDayModel({required this.date, required this.daysLeft});

  // Parses the day from JSON.
  factory RamadanReminderDayModel.fromJson(Map<String, dynamic> json) => RamadanReminderDayModel(
        date: DateTime.parse(json['date'] as String),
        daysLeft: json['daysLeft'] as int,
      );

  // Builds a placeholder day for Skeletonizer loading states.
  factory RamadanReminderDayModel.dummy() => RamadanReminderDayModel(date: DateTime(2027, 2), daysLeft: 7);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [date, daysLeft];
}
