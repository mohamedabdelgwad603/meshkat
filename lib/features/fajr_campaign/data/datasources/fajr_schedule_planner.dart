import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/planned_notification_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:timezone/timezone.dart' as tz;

// Decides which Fajr notifications to set for the coming days, without touching the platform.
class FajrSchedulePlanner {
  // Days scheduled ahead at most: iOS keeps at most 64 pending notifications, Android has no such limit.
  static const int iosDays = 7;
  static const int androidDays = 30;

  // iOS slots left for this feature after the 5 daily reminders, the refresh notice and a snooze.
  static const int iosBudget = 64 - 5 - 1 - 1;

  // Returns how many days iOS can schedule ahead with the given settings without passing its 64 limit.
  static int iosDaysFor(FajrSettingsModel settings) {
    final perDay = perDayCount(settings);
    if (perDay == 0) return iosDays;
    return (iosBudget ~/ perDay).clamp(1, iosDays).toInt();
  }

  // Returns how many notifications one day needs with the given settings.
  static int perDayCount(FajrSettingsModel settings) {
    if (!settings.masterEnabled) return 0;
    return (settings.alarmEnabled ? 1 : 0) +
        (settings.bedtimeEnabled ? 1 : 0) +
        settings.prayerNotifications.where((m) => !_skipped(settings, m)).length;
  }

  // Returns the notifications to set for the given days, skipping moments already past.
  List<PlannedNotificationModel> plan({
    required FajrSettingsModel settings,
    required List<PrayerDayModel> days,
    required DateTime now,
  }) {
    final planned = <PlannedNotificationModel>[];
    if (!settings.masterEnabled) return planned;
    final count = PrayerMoment.values.length;
    for (var d = 0; d < days.length; d++) {
      final day = days[d];
      if (settings.alarmEnabled) {
        final when = day.fajr.subtract(Duration(minutes: settings.alarmMinutesBefore));
        _add(
            planned,
            now,
            PlannedNotificationModel(
              id: PlannedNotificationModel.alarmBase + d,
              kind: PlannedKind.alarm,
              when: when,
              dayIndex: d,
            ));
      }
      if (settings.bedtimeEnabled) {
        _add(
            planned,
            now,
            PlannedNotificationModel(
              id: PlannedNotificationModel.bedtimeBase + d,
              kind: PlannedKind.bedtime,
              when: _bedtime(settings, day),
              dayIndex: d,
            ));
      }
      for (var i = 0; i < count; i++) {
        final moment = PrayerMoment.values[i];
        if (_skipped(settings, moment) || !settings.prayerNotifications.contains(moment)) continue;
        _add(
            planned,
            now,
            PlannedNotificationModel(
              id: PlannedNotificationModel.prayerBase + d * count + i,
              kind: PlannedKind.prayer,
              when: moment.timeIn(day).subtract(Duration(minutes: settings.prayerLeadMinutes)),
              dayIndex: d,
              prayer: moment,
            ));
      }
    }
    if (planned.isNotEmpty && days.isNotEmpty) {
      final last = days.last;
      _add(
          planned,
          now,
          PlannedNotificationModel(
            id: PlannedNotificationModel.refreshId,
            kind: PlannedKind.refresh,
            when: tz.TZDateTime(last.dhuhr.location, last.date.year, last.date.month, last.date.day, 12),
            dayIndex: days.length - 1,
          ));
    }
    return planned;
  }

  // Tells whether the Fajr notification is left out because the Fajr alarm already wakes the user.
  static bool _skipped(FajrSettingsModel settings, PrayerMoment moment) =>
      moment == PrayerMoment.fajr && settings.alarmEnabled;

  // Returns the bedtime reminder moment of a day: a fixed clock time, or the given offset after Isha.
  static DateTime _bedtime(FajrSettingsModel settings, PrayerDayModel day) {
    if (settings.bedtimeMode == BedtimeMode.afterIsha) {
      return day.isha.add(Duration(minutes: settings.bedtimeOffsetMinutes));
    }
    final date = day.date;
    return tz.TZDateTime(
        day.isha.location, date.year, date.month, date.day, settings.bedtimeHour, settings.bedtimeMinute);
  }

  // Adds the notification only when its moment is still ahead.
  static void _add(List<PlannedNotificationModel> list, DateTime now, PlannedNotificationModel item) {
    if (item.when.isAfter(now)) list.add(item);
  }
}
