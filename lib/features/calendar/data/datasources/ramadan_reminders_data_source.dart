import 'dart:io';

import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/notification_requests.dart';
import 'package:mishkat/features/calendar/data/models/ramadan_reminder_day_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/ramadan_reminders_params.dart';

// Sets the daily Ramadan countdown notifications on the device, following the app-notifications switch.
abstract class RamadanRemindersDataSource {
  // Days scheduled ahead: iOS keeps at most 64 pending notifications, Android has no such limit.
  int get daysAhead;

  // Replaces the scheduled countdown notifications with the given days, or only clears them when notifications are off.
  Future<void> schedule(List<RamadanReminderDayModel> days, RamadanRemindersParams params);
}

// Local notifications implementation of RamadanRemindersDataSource.
class RamadanRemindersDataSourceImp implements RamadanRemindersDataSource {
  // Id range of the countdown notifications, apart from the daily reminders and the Fajr campaign.
  static const int firstId = 6000;
  static const int lastId = 6099;

  // Days scheduled ahead on iOS, counted in the Fajr campaign's share of the 64 pending notifications.
  static const int iosDays = 7;
  static const int androidDays = 30;

  // Time of day the countdown notification comes.
  static const int hour = 10;

  final LocalNotificationsService _notifications;
  final CacheHelper _cache;

  // Creates the data source with the notifications service and the cache.
  RamadanRemindersDataSourceImp(this._notifications, this._cache);

  // Days scheduled ahead: iOS keeps at most 64 pending notifications, Android has no such limit.
  @override
  int get daysAhead => Platform.isIOS ? iosDays : androidDays;

  // Replaces the scheduled countdown notifications with the given days, or only clears them when notifications are off.
  @override
  Future<void> schedule(List<RamadanReminderDayModel> days, RamadanRemindersParams params) async {
    await _notifications.cancelIdRange(firstId, lastId);
    if (_cache.readString(CacheKeys.appNotifications) == 'false') return;
    final now = DateTime.now();
    for (var i = 0; i < days.length && firstId + i <= lastId; i++) {
      final day = days[i];
      final when = DateTime(day.date.year, day.date.month, day.date.day, hour);
      final body = params.bodies[day.daysLeft];
      if (!when.isAfter(now) || body == null) continue;
      await _notifications.scheduleOneShot(
        OneShotNotificationRequest(
          id: firstId + i,
          title: params.title,
          body: body,
          when: when,
          channel: OneShotChannel.ramadan,
        ),
        exact: false,
      );
    }
  }
}
