import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:timezone/timezone.dart' as tz;

// The day's moments that can have a notification: the five prayers and sunrise, which ends Fajr's time.
enum PrayerMoment {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  // Returns this moment's time on the given day.
  tz.TZDateTime timeIn(PrayerDayModel day) {
    switch (this) {
      case PrayerMoment.fajr:
        return day.fajr;
      case PrayerMoment.sunrise:
        return day.sunrise;
      case PrayerMoment.dhuhr:
        return day.dhuhr;
      case PrayerMoment.asr:
        return day.asr;
      case PrayerMoment.maghrib:
        return day.maghrib;
      case PrayerMoment.isha:
        return day.isha;
    }
  }

  // Returns the emoji that leads this moment's notification title.
  String get emoji {
    switch (this) {
      case PrayerMoment.fajr:
        return '🌄';
      case PrayerMoment.sunrise:
        return '🌅';
      case PrayerMoment.dhuhr:
        return '☀️';
      case PrayerMoment.asr:
        return '🌤️';
      case PrayerMoment.maghrib:
        return '🌇';
      case PrayerMoment.isha:
        return '🌙';
    }
  }

  // Returns the translation key of this moment's name.
  String get nameKey {
    switch (this) {
      case PrayerMoment.fajr:
        return TextManager.prayerFajr;
      case PrayerMoment.sunrise:
        return TextManager.prayerSunrise;
      case PrayerMoment.dhuhr:
        return TextManager.prayerDhuhr;
      case PrayerMoment.asr:
        return TextManager.prayerAsr;
      case PrayerMoment.maghrib:
        return TextManager.prayerMaghrib;
      case PrayerMoment.isha:
        return TextManager.prayerIsha;
    }
  }
}
