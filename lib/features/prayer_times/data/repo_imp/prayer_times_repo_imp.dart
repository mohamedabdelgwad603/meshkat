import 'dart:ui';

import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/prayer_times/data/datasources/cities_local_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/device_location_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_calculator_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_local_data_source.dart';
import 'package:mishkat/features/prayer_times/data/models/city_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_method.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/data/requests_params/prayer_times_params.dart';
import 'package:mishkat/features/prayer_times/domain/repo/prayer_times_repo.dart';
import 'package:timezone/timezone.dart' as tz;

// Implementation of PrayerTimesRepo that keeps everything on the device.
class PrayerTimesRepoImp implements PrayerTimesRepo {
  final PrayerTimesLocalDataSource _local;
  final DeviceLocationDataSource _device;
  final CitiesLocalDataSource _cities;
  final PrayerTimesCalculatorDataSource _calculator;

  // Beyond this distance from the nearest bundled city, the country comes from the device region instead.
  static const double _maxCountryDistanceKm = 400;

  // Creates the repository with its data sources.
  PrayerTimesRepoImp(this._local, this._device, this._cities, this._calculator);

  // Returns the saved location, or null before the user chose one.
  @override
  PrayerLocationModel? getSavedLocation() => _local.getLocation();

  // Returns the saved calculation settings.
  @override
  PrayerSettingsModel getSettings() => _local.getSettings();

  // Saves the calculation settings.
  @override
  Future<Either<Failure, PrayerSettingsModel>> saveSettings(PrayerSettingsModel settings) =>
      safeExecute(request: () async {
        await _local.saveSettings(settings);
        return settings;
      });

  // Asks for location permission, reads a coarse position and saves it as the location.
  @override
  Future<Either<Failure, PrayerLocationModel>> locateDevice() => safeExecute(request: () async {
        final (lat, lng) = await _device.getPosition();
        await _device.syncTimezone();
        final location = await _deviceLocation(lat, lng);
        await _local.saveLocation(location);
        return location;
      });

  // Returns the device position as a new location when it moved more than the given distance, without prompting.
  @override
  Future<Either<Failure, PrayerLocationModel?>> refreshDeviceLocation(PrayerLocationModel current, double minKm) =>
      safeExecute(request: () async {
        if (current.isManual) return null;
        final position = await _device.getPositionIfAllowed();
        if (position == null || current.distanceKmTo(position.$1, position.$2) < minKm) return null;
        final location = await _deviceLocation(position.$1, position.$2);
        await _local.saveLocation(location);
        return location;
      });

  // Saves a city picked by hand as the location.
  @override
  Future<Either<Failure, PrayerLocationModel>> selectCity(CityModel city) => safeExecute(request: () async {
        final location = PrayerLocationModel(
          latitude: city.latitude,
          longitude: city.longitude,
          countryCode: city.countryCode,
          nameEn: city.nameEn,
          nameAr: city.nameAr,
          timezone: city.timezone,
        );
        await _local.saveLocation(location);
        return location;
      });

  // Returns every bundled city with the country names.
  @override
  Future<Either<Failure, CitiesDataModel>> getCities() => safeExecute(request: _cities.getCities);

  // Returns cities matching the query.
  @override
  Future<Either<Failure, List<CityModel>>> searchCities(String query) =>
      safeExecute(request: () => _cities.search(query));

  // Calculates one day's prayer times.
  @override
  Either<Failure, PrayerDayModel> calculateDay(PrayerTimesParams params) {
    try {
      return Right(_calculator.calculate(params));
    } catch (_) {
      return const Left(ServerFailure(TextManager.errorUnknown));
    }
  }

  // Returns the calculation method used for the place.
  @override
  PrayerMethod resolveMethod(PrayerLocationModel location, PrayerSettingsModel settings) =>
      _calculator.resolveMethod(location, settings);

  // Updates the local timezone from the device and returns true when it changed.
  @override
  Future<bool> syncTimezone() async {
    try {
      return await _device.syncTimezone();
    } catch (_) {
      return false;
    }
  }

  // Returns today's date at the given place.
  @override
  DateTime todayAt(PrayerLocationModel location) {
    final now = tz.TZDateTime.now(_calculator.resolveTimezone(location));
    return DateTime(now.year, now.month, now.day);
  }

  // Returns the time left until the next calendar day starts at the given place.
  @override
  Duration timeUntilNextDay(PrayerLocationModel location) {
    final zone = _calculator.resolveTimezone(location);
    final now = tz.TZDateTime.now(zone);
    return tz.TZDateTime(zone, now.year, now.month, now.day + 1).difference(now);
  }

  // Opens the app's page in the system settings.
  @override
  Future<void> openAppSettings() => _device.openAppSettings();

  // Opens the device's location settings.
  @override
  Future<void> openLocationSettings() => _device.openLocationSettings();

  // Returns true when switched-off location can be turned on from a dialog inside the app.
  @override
  bool get turnsOnLocationInApp => _device.turnsOnLocationInApp;

  // Returns true once the app has asked for the location on its first launch.
  @override
  bool wasLocationAsked() => _local.wasLocationAsked();

  // Remembers that the first-launch location request was made.
  @override
  Future<void> markLocationAsked() => _local.markLocationAsked();

  // Builds a device location named after the nearest bundled city, taking the country from the region when far from any.
  Future<PrayerLocationModel> _deviceLocation(double lat, double lng) async {
    final (city, distance) = await _cities.nearest(lat, lng);
    final countryCode = distance <= _maxCountryDistanceKm
        ? city.countryCode
        : (PlatformDispatcher.instance.locale.countryCode ?? city.countryCode);
    return PrayerLocationModel(
      latitude: lat,
      longitude: lng,
      countryCode: countryCode,
      nameEn: city.nameEn,
      nameAr: city.nameAr,
    );
  }
}
