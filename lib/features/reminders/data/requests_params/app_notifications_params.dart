import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';

// Turns the app's own notifications on or off, with the texts needed to schedule the reminders again.
class AppNotificationsParams {
  final bool enabled;
  final String languageCode;
  final ScheduleRemindersParams reminders;

  // Creates the params.
  const AppNotificationsParams({required this.enabled, required this.languageCode, required this.reminders});

  // Serializes the params.
  Map<String, dynamic> toJson() => {'enabled': enabled, 'language': languageCode, 'reminders': reminders.toJson()};
}
