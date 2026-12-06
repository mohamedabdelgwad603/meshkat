import 'dart:io';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mishkat/core/errors/exceptions.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:timezone/timezone.dart' as tz;

// Reads the device position, location permission and timezone; nothing is sent anywhere.
abstract class DeviceLocationDataSource {
  // Asks for when-in-use permission if needed and returns a coarse position, throwing a translated failure otherwise.
  Future<(double, double)> getPosition();

  // Returns true when the system can turn location on from a dialog inside the app (Android only).
  bool get turnsOnLocationInApp;

  // Returns a coarse position only when permission was already granted, without prompting, or null.
  Future<(double, double)?> getPositionIfAllowed();

  // Makes the device's current timezone the local one and returns true when it changed.
  Future<bool> syncTimezone();

  // Opens the app's page in the system settings.
  Future<void> openAppSettings();

  // Opens the device's location settings.
  Future<void> openLocationSettings();
}

// Geolocator implementation of DeviceLocationDataSource.
class DeviceLocationDataSourceImp implements DeviceLocationDataSource {
  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.low,
    timeLimit: Duration(seconds: 15),
  );

  // Leaves time for the user to answer Android's «turn on location» dialog before giving up.
  static const LocationSettings _afterTurningOnSettings = LocationSettings(
    accuracy: LocationAccuracy.low,
    timeLimit: Duration(seconds: 60),
  );

  // Asks for permission and returns a coarse position; on Android, switched-off location shows the system turn-on dialog.
  @override
  Future<(double, double)> getPosition() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw const ServerException(TextManager.locationDenied);
    }
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn && !turnsOnLocationInApp) throw const ServerException(TextManager.locationServiceOff);
    return _read(serviceOn ? _settings : _afterTurningOnSettings);
  }

  // Returns true when the system can turn location on from a dialog inside the app (Android only).
  @override
  bool get turnsOnLocationInApp => Platform.isAndroid;

  // Returns a coarse position only when permission was already granted, without prompting, or null.
  @override
  Future<(double, double)?> getPositionIfAllowed() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) return null;
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      return await _read(_settings);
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

  // Opens the device's location settings.
  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  // Reads the current position, falling back to the last known one when a fix takes too long.
  Future<(double, double)> _read(LocationSettings settings) async {
    try {
      final position = await Geolocator.getCurrentPosition(locationSettings: settings);
      return (position.latitude, position.longitude);
    } on LocationServiceDisabledException {
      throw const ServerException(TextManager.locationServiceOff);
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) throw const ServerException(TextManager.locationUnavailable);
      return (last.latitude, last.longitude);
    }
  }
}
