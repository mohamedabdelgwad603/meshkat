import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mishkat/core/errors/exceptions.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:timezone/timezone.dart' as tz;

// Reads the device position, location permission and timezone; nothing is sent anywhere.
abstract class DeviceLocationDataSource {
  // Asks for when-in-use permission if needed and returns a coarse position, throwing a translated failure otherwise.
  Future<(double, double)> getPosition();

  // Returns a coarse position only when permission was already granted, without prompting, or null.
  Future<(double, double)?> getPositionIfAllowed();

  // Makes the device's current timezone the local one and returns true when it changed.
  Future<bool> syncTimezone();

  // Opens the app's page in the system settings.
  Future<void> openAppSettings();
}

// Geolocator implementation of DeviceLocationDataSource.
class DeviceLocationDataSourceImp implements DeviceLocationDataSource {
  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.low,
    timeLimit: Duration(seconds: 15),
  );

  // Asks for when-in-use permission if needed and returns a coarse position, throwing a translated failure otherwise.
  @override
  Future<(double, double)> getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const ServerException(TextManager.locationServiceOff);
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const ServerException(TextManager.locationDenied);
    }
    return _read();
  }

  // Returns a coarse position only when permission was already granted, without prompting, or null.
  @override
  Future<(double, double)?> getPositionIfAllowed() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) return null;
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      return await _read();
    } catch (_) {
      return null;
    }
  }

  // Makes the device's current timezone the local one and returns true when it changed.
  @override
  Future<bool> syncTimezone() async {
    final zone = (await FlutterTimezone.getLocalTimezone()).identifier;
    if (zone == tz.local.name) return false;
    tz.setLocalLocation(tz.getLocation(zone));
    return true;
  }

  // Opens the app's page in the system settings.
  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  // Reads the current position, falling back to the last known one when a fix takes too long.
  Future<(double, double)> _read() async {
    try {
      final position = await Geolocator.getCurrentPosition(locationSettings: _settings);
      return (position.latitude, position.longitude);
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) throw const ServerException(TextManager.locationUnavailable);
      return (last.latitude, last.longitude);
    }
  }
}
