import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:timezone/timezone.dart' as tz;

// One day's prayer times as wall-clock times in the location's timezone.
class PrayerDayModel {
  final DateTime date;
  final tz.TZDateTime fajr;
  final tz.TZDateTime sunrise;
  final tz.TZDateTime dhuhr;
  final tz.TZDateTime asr;
  final tz.TZDateTime maghrib;
  final tz.TZDateTime isha;

  // Creates the day.
  const PrayerDayModel({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  // Returns the time of the given prayer.
  tz.TZDateTime timeOf(DailyPrayer prayer) {
    switch (prayer) {
      case DailyPrayer.fajr:
        return fajr;
      case DailyPrayer.dhuhr:
        return dhuhr;
      case DailyPrayer.asr:
        return asr;
      case DailyPrayer.maghrib:
        return maghrib;
      case DailyPrayer.isha:
        return isha;
    }
  }

  // Returns the first prayer of this day still ahead of the given moment, or null after Isha.
  DailyPrayer? nextAfter(DateTime moment) {
    for (final prayer in DailyPrayer.values) {
      if (timeOf(prayer).isAfter(moment)) return prayer;
    }
    return null;
  }

  // Builds a placeholder day for Skeletonizer loading states.
  factory PrayerDayModel.dummy() {
    final utc = tz.getLocation('UTC');
    tz.TZDateTime at(int h, int m) => tz.TZDateTime(utc, 2026, 1, 1, h, m);
    return PrayerDayModel(
      date: DateTime(2026),
      fajr: at(5, 0),
      sunrise: at(6, 30),
      dhuhr: at(12, 0),
      asr: at(15, 15),
      maghrib: at(17, 30),
      isha: at(19, 0),
    );
  }
}
