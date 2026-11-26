import 'dart:convert';

// What a Fajr alarm notification carries, so a tap or a snooze knows which alarm it was.
class AlarmPayloadModel {
  final int id;
  final String sound;
  final bool vibrate;
  final int timeoutMinutes;
  final bool snoozed;

  static const String type = 'fajr_alarm';

  // Creates the payload.
  const AlarmPayloadModel({
    required this.id,
    required this.sound,
    required this.vibrate,
    required this.timeoutMinutes,
    this.snoozed = false,
  });

  // Serializes the payload to the notification's string.
  String encode() => jsonEncode({
        'type': type,
        'id': id,
        'sound': sound,
        'vibrate': vibrate,
        'timeout': timeoutMinutes,
        'snoozed': snoozed,
      });

  // Parses a notification payload, or returns null when it is not a Fajr alarm.
  static AlarmPayloadModel? decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      if (json['type'] != type) return null;
      return AlarmPayloadModel(
        id: json['id'] as int,
        sound: json['sound'] as String,
        vibrate: json['vibrate'] as bool? ?? true,
        timeoutMinutes: json['timeout'] as int? ?? 10,
        snoozed: json['snoozed'] as bool? ?? false,
      );
    } catch (_) {
      return null;
    }
  }
}
