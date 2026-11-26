import 'package:adhan/adhan.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_method.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/data/requests_params/prayer_times_params.dart';
import 'package:timezone/timezone.dart' as tz;

// Calculates prayer times on the device with the adhan library, without any network access.
abstract class PrayerTimesCalculatorDataSource {
  // Returns the prayer times of the given date at the given place, in the place's timezone.
  PrayerDayModel calculate(PrayerTimesParams params);

  // Returns the calculation method used for the place, honouring the user's override.
  PrayerMethod resolveMethod(PrayerLocationModel location, PrayerSettingsModel settings);

  // Returns the timezone of the place: the picked city's zone or the device's own.
  tz.Location resolveTimezone(PrayerLocationModel location);
}

// Adhan implementation of PrayerTimesCalculatorDataSource.
class PrayerTimesCalculatorDataSourceImp implements PrayerTimesCalculatorDataSource {
  // Latitude above which the seventh-of-the-night rule is used automatically.
  static const double highLatitudeThreshold = 48;

  // Returns the prayer times of the given date at the given place, in the place's timezone.
  @override
  PrayerDayModel calculate(PrayerTimesParams params) {
    final location = params.location;
    final settings = params.settings;
    final zone = resolveTimezone(location);
    final parameters = resolveMethod(location, settings).parameters()
      ..madhab = settings.madhab == AsrMadhab.hanafi ? Madhab.hanafi : Madhab.shafi
      ..highLatitudeRule = _highLatitudeRule(settings.highLatitude, location.latitude)
      ..adjustments = PrayerAdjustments(
        fajr: settings.adjustmentOf(DailyPrayer.fajr),
        dhuhr: settings.adjustmentOf(DailyPrayer.dhuhr),
        asr: settings.adjustmentOf(DailyPrayer.asr),
        maghrib: settings.adjustmentOf(DailyPrayer.maghrib),
        isha: settings.adjustmentOf(DailyPrayer.isha),
      );
    final date = params.date;
    final times = PrayerTimes.utc(
      Coordinates(location.latitude, location.longitude),
      DateComponents(date.year, date.month, date.day),
      parameters,
    );
    tz.TZDateTime local(DateTime utc) => tz.TZDateTime.from(utc, zone);
    return PrayerDayModel(
      date: DateTime(date.year, date.month, date.day),
      fajr: local(times.fajr),
      sunrise: local(times.sunrise),
      dhuhr: local(times.dhuhr),
      asr: local(times.asr),
      maghrib: local(times.maghrib),
      isha: local(times.isha),
    );
  }

  // Returns the calculation method used for the place, honouring the user's override.
  @override
  PrayerMethod resolveMethod(PrayerLocationModel location, PrayerSettingsModel settings) =>
      settings.method ?? PrayerMethod.forCountry(location.countryCode);

  // Returns the timezone of the place: the picked city's zone or the device's own.
  @override
  tz.Location resolveTimezone(PrayerLocationModel location) =>
      location.timezone == null ? tz.local : tz.getLocation(location.timezone!);

  // Maps the user's high-latitude choice to an adhan rule, choosing by latitude when automatic.
  static HighLatitudeRule _highLatitudeRule(HighLatitudeOption option, double latitude) {
    switch (option) {
      case HighLatitudeOption.middleOfTheNight:
        return HighLatitudeRule.middle_of_the_night;
      case HighLatitudeOption.seventhOfTheNight:
        return HighLatitudeRule.seventh_of_the_night;
      case HighLatitudeOption.twilightAngle:
        return HighLatitudeRule.twilight_angle;
      case HighLatitudeOption.auto:
        return latitude.abs() > highLatitudeThreshold
            ? HighLatitudeRule.seventh_of_the_night
            : HighLatitudeRule.middle_of_the_night;
    }
  }
}
