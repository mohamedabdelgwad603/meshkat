// A notification the user tapped, or one of its action buttons, with the payload it carried.
class NotificationTap {
  final String? actionId;
  final String? payload;

  // Creates the tap.
  const NotificationTap({this.actionId, this.payload});
}

// Kinds of one-time notifications, each shown on its own Android channel.
enum OneShotChannel { bedtime, prayer, sunrise, refresh, ramadan }

// A ringing alarm notification: insistent sound on the alarm stream until the user acts or it times out.
class AlarmNotificationRequest {
  final int id;
  final String title;
  final String body;
  final DateTime when;
  final String sound;
  final bool vibrate;
  final int timeoutMinutes;
  final String? snoozeLabel;
  final String payload;

  // Creates the request; a null snooze label means no snooze button.
  const AlarmNotificationRequest({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.sound,
    required this.vibrate,
    required this.timeoutMinutes,
    required this.payload,
    this.snoozeLabel,
  });
}

// A notification shown once at the given moment, optionally with one action button.
class OneShotNotificationRequest {
  final int id;
  final String title;
  final String body;
  final DateTime when;
  final OneShotChannel channel;
  final String? actionId;
  final String? actionLabel;
  final String? payload;

  // Creates the request.
  const OneShotNotificationRequest({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.channel,
    this.actionId,
    this.actionLabel,
    this.payload,
  });
}
