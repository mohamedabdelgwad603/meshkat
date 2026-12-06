import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';

// Stores the last prayer-times location and the user's calculation settings on the device.
abstract class PrayerTimesLocalDataSource {
  // Returns the saved location, or null before the first one.
  PrayerLocationModel? getLocation();

  // Saves the location.
  Future<void> saveLocation(PrayerLocationModel location);

  // Returns the saved calculation settings, or the defaults.
  PrayerSettingsModel getSettings();

  // Saves the calculation settings.
  Future<void> saveSettings(PrayerSettingsModel settings);

  // Returns true once the app has asked for the location on its first launch.
  bool wasLocationAsked();

  // Remembers that the first-launch location request was made.
  Future<void> markLocationAsked();
}

// SharedPreferences implementation of PrayerTimesLocalDataSource.
class PrayerTimesLocalDataSourceImp implements PrayerTimesLocalDataSource {
  final CacheHelper _cache;

  // Creates the data source with the cache helper.
  PrayerTimesLocalDataSourceImp(this._cache);

  // Returns the saved location, or null before the first one.
  @override
  PrayerLocationModel? getLocation() {
    final json = _cache.readJson(CacheKeys.prayerLocation);
    return json is Map<String, dynamic> ? PrayerLocationModel.fromJson(json) : null;
  }

  // Saves the location.
  @override
  Future<void> saveLocation(PrayerLocationModel location) =>
      _cache.saveJson(CacheKeys.prayerLocation, location.toJson());

  // Returns the saved Asr convention and adjustments; the method and high-latitude rule are always automatic.
  @override
  PrayerSettingsModel getSettings() {
    final json = _cache.readJson(CacheKeys.prayerSettings);
    final saved = json is Map<String, dynamic> ? PrayerSettingsModel.fromJson(json) : const PrayerSettingsModel();
    return saved.copyWith(clearMethod: true, highLatitude: HighLatitudeOption.auto);
  }

  // Saves the calculation settings.
  @override
  Future<void> saveSettings(PrayerSettingsModel settings) =>
      _cache.saveJson(CacheKeys.prayerSettings, settings.toJson());

  // Returns true once the app has asked for the location on its first launch.
  @override
  bool wasLocationAsked() => _cache.readString(CacheKeys.prayerLocationAsked) != null;

  // Remembers that the first-launch location request was made.
  @override
  Future<void> markLocationAsked() => _cache.saveString(CacheKeys.prayerLocationAsked, '1');
}
