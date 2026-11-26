import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Lets the alarm screen show over the lock screen on Android only while it is open.
abstract class LockScreenDataSource {
  // Turns showing over the lock screen and waking the screen on or off.
  Future<void> showOverLockScreen(bool enabled);
}

// Method-channel implementation of LockScreenDataSource; does nothing outside Android.
class LockScreenDataSourceImp implements LockScreenDataSource {
  static const MethodChannel _channel = MethodChannel('mishkat/lock_screen');

  // Turns showing over the lock screen and waking the screen on or off.
  @override
  Future<void> showOverLockScreen(bool enabled) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>('showOverLockScreen', enabled);
    } catch (e) {
      debugPrint('LockScreenDataSource: $e');
    }
  }
}
