import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/notification_requests.dart';

// Checks that prayer notifications are built to ring on Android and iOS.
void main() {
  final details = LocalNotificationsService.oneShotDetails(
    OneShotNotificationRequest(
        id: 4000, title: 'حان الآن موعد صلاة الظهر', body: '', when: DateTime(2026), channel: OneShotChannel.prayer),
  );

  test('Android uses its own high-importance prayer channel with the default sound', () {
    final android = details.android!;
    expect(android.channelId, 'prayer_times');
    expect(android.importance, Importance.high);
    expect(android.priority, Priority.high);
    expect(android.playSound, isTrue);
    expect(android.sound, isNull, reason: 'null means the system default notification sound');
  });

  test('iOS asks for the default sound, which the plugin also attaches when the app is closed', () {
    final ios = details.iOS!;
    expect(ios.presentSound, isTrue);
    expect(ios.sound, isNull, reason: 'null with presentSound means UNNotificationSound.defaultSound');
    expect(ios.presentAlert, isTrue);
  });
}
