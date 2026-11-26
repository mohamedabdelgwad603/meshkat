import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';

// The kinds of notifications the Fajr campaign schedules.
enum PlannedKind { alarm, bedtime, prayer, refresh }

// One notification the schedule planner decided to set, with its id and moment.
class PlannedNotificationModel {
  final int id;
  final PlannedKind kind;
  final DateTime when;
  final PrayerMoment? prayer;
  final int dayIndex;

  // Id ranges, one per kind, so turning a kind off cancels only its own notifications.
  static const int alarmBase = 2000;
  static const int snoozeId = 2100;
  static const int bedtimeBase = 3000;
  static const int prayerBase = 4000;
  static const int refreshId = 5000;
  static const int firstId = alarmBase;
  static const int lastId = 5999;

  // Creates the planned notification.
  const PlannedNotificationModel({
    required this.id,
    required this.kind,
    required this.when,
    required this.dayIndex,
    this.prayer,
  });
}
