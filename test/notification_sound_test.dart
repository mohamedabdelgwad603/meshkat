import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/notification_requests.dart';

// Checks that prayer notifications ring with the system sound and the sunrise one with the bundled birdsong.
void main() {
  // Builds the platform details of a notification on the given channel.
  NotificationDetails details(OneShotChannel channel) => LocalNotificationsService.oneShotDetails(
        OneShotNotificationRequest(
            id: 4000, title: 'حان الآن موعد صلاة الظهر', body: '', when: DateTime(2026), channel: channel),
      );

  test('prayers use their high-importance channel with the system sound on Android and iOS', () {
    final prayer = details(OneShotChannel.prayer);
    expect(prayer.android!.channelId, 'prayer_times');
    expect(prayer.android!.importance, Importance.high);
    expect(prayer.android!.priority, Priority.high);
    expect(prayer.android!.playSound, isTrue);
    expect(prayer.android!.sound, isNull, reason: 'null means the system default notification sound');
    expect(prayer.iOS!.presentSound, isTrue);
    expect(prayer.iOS!.sound, isNull, reason: 'null with presentSound means UNNotificationSound.defaultSound');
    expect(prayer.iOS!.presentAlert, isTrue);
  });

  test('sunrise has its own Android channel and plays the bundled birdsong on both platforms', () {
    final sunrise = details(OneShotChannel.sunrise);
    expect(sunrise.android!.channelId, 'prayer_sunrise', reason: 'Android fixes a channel sound once it exists');
    expect((sunrise.android!.sound! as RawResourceAndroidNotificationSound).sound, 'sunrise_birds');
    expect(sunrise.iOS!.sound, 'sunrise_birds.caf');
    expect(File('android/app/src/main/res/raw/sunrise_birds.m4a').existsSync(), isTrue);
    expect(File('ios/Runner/sunrise_birds.caf').existsSync(), isTrue);
    expect(File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(), contains('sunrise_birds.caf in Resources'));
  });
}
