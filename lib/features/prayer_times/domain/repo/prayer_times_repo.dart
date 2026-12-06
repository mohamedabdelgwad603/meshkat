import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/prayer_times/data/models/city_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_method.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/data/requests_params/prayer_times_params.dart';

// Contract for calculating prayer times on the device and remembering where and how.
abstract class PrayerTimesRepo {
  // Returns the saved location, or null before the user chose one.
  PrayerLocationModel? getSavedLocation();

  // Returns the saved calculation settings.
  PrayerSettingsModel getSettings();

  // Saves the calculation settings.
  Future<Either<Failure, PrayerSettingsModel>> saveSettings(PrayerSettingsModel settings);

  // Asks for location permission, reads a coarse position and saves it as the location.
  Future<Either<Failure, PrayerLocationModel>> locateDevice();

  // Returns the device position as a new location when it moved more than the given distance, without prompting.
  Future<Either<Failure, PrayerLocationModel?>> refreshDeviceLocation(PrayerLocationModel current, double minKm);

  // Saves a city picked by hand as the location.
  Future<Either<Failure, PrayerLocationModel>> selectCity(CityModel city);

  // Returns every bundled city with the country names.
  Future<Either<Failure, CitiesDataModel>> getCities();

  // Returns cities matching the query.
  Future<Either<Failure, List<CityModel>>> searchCities(String query);

  // Calculates one day's prayer times.
  Either<Failure, PrayerDayModel> calculateDay(PrayerTimesParams params);

  // Returns the calculation method used for the place.
  PrayerMethod resolveMethod(PrayerLocationModel location, PrayerSettingsModel settings);

  // Updates the local timezone from the device and returns true when it changed.
  Future<bool> syncTimezone();

  // Returns today's date at the given place.
  DateTime todayAt(PrayerLocationModel location);

  // Returns the time left until the next calendar day starts at the given place.
  Duration timeUntilNextDay(PrayerLocationModel location);

  // Opens the app's page in the system settings.
  Future<void> openAppSettings();

  // Opens the device's location settings.
  Future<void> openLocationSettings();

  // Returns true when switched-off location can be turned on from a dialog inside the app.
  bool get turnsOnLocationInApp;

  // Returns true once the app has asked for the location on its first launch.
  bool wasLocationAsked();

  // Remembers that the first-launch location request was made.
  Future<void> markLocationAsked();
}
