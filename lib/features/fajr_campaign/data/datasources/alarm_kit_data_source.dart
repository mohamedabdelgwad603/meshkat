import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Schedules full-screen Fajr alarms with Apple's AlarmKit on iOS 26 and later, through the app's Swift channel.
abstract class AlarmKitDataSource {
  // Tells whether AlarmKit can be used on this device.
  Future<bool> isAvailable();

  // Asks the user to allow alarms and returns whether they are allowed.
  Future<bool> requestAuthorization();

  // Schedules a one-time alarm at the given moment.
  Future<void> schedule(
      {required int id,
      required DateTime when,
      required String title,
      required String stopLabel,
      required String sound});

  // Cancels every alarm the app has scheduled.
  Future<void> cancelAll();
}

// Method-channel implementation of AlarmKitDataSource; everywhere else than iOS it reports AlarmKit as unavailable.
class AlarmKitDataSourceImp implements AlarmKitDataSource {
  static const MethodChannel _channel = MethodChannel('mishkat/alarmkit');
  bool? _available;

  // Tells whether AlarmKit can be used on this device.
  @override
  Future<bool> isAvailable() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return false;
    try {
      return _available ??= await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } catch (_) {
      return false;
    }
  }

  // Asks the user to allow alarms and returns whether they are allowed.
  @override
  Future<bool> requestAuthorization() async {
    if (!await isAvailable()) return false;
    return await _channel.invokeMethod<bool>('requestAuthorization') ?? false;
  }

  // Schedules a one-time alarm at the given moment, using a stable UUID built from the id.
  @override
  Future<void> schedule({
    required int id,
    required DateTime when,
    required String title,
    required String stopLabel,
    required String sound,
  }) =>
      _channel.invokeMethod<bool>('schedule', {
        'id': '00000000-0000-4000-8000-${id.toString().padLeft(12, '0')}',
        'epochMs': when.millisecondsSinceEpoch,
        'title': title,
        'stopLabel': stopLabel,
        'sound': '$sound.caf',
      });

  // Cancels every alarm the app has scheduled.
  @override
  Future<void> cancelAll() async {
    if (await isAvailable()) await _channel.invokeMethod<bool>('cancelAll');
  }
}
