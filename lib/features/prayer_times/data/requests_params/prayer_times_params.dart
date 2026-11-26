import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';

// The place, settings and calendar date to calculate prayer times for.
class PrayerTimesParams {
  final PrayerLocationModel location;
  final PrayerSettingsModel settings;
  final DateTime date;

  // Creates the params; only the year, month and day of the date are used.
  const PrayerTimesParams({required this.location, required this.settings, required this.date});

  // Serializes the params.
  Map<String, dynamic> toJson() => {
        'location': location.toJson(),
        'settings': settings.toJson(),
        'date': '${date.year}-${date.month}-${date.day}',
      };
}
