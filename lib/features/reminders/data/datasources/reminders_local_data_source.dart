import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/push_notifications_service.dart';
import 'package:mishkat/features/reminders/data/models/daily_reminder_model.dart';
import 'package:mishkat/features/reminders/data/requests_params/app_notifications_params.dart';
import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';

// Schedules the daily reminders on the device and keeps the app-notifications switch.
abstract class RemindersLocalDataSource {
  // Schedules every daily reminder, or clears them when the app's notifications are off.
  Future<void> scheduleDailyReminders(ScheduleRemindersParams params);

  // Returns whether the app's notifications are on.
  Future<bool> getEnabled();

  // Turns the app's notifications on or off and returns whether the device allows notifications.
  Future<bool> setEnabled(AppNotificationsParams params);

  // Returns whether the device allows this app's notifications, without asking.
  Future<bool> areAllowed();

  // Opens this app's notification settings on the device.
  Future<void> openSettings();
}

// Local notifications implementation of RemindersLocalDataSource.
class RemindersLocalDataSourceImp implements RemindersLocalDataSource {
  final LocalNotificationsService _notifications;
  final PushNotificationsService _push;
  final CacheHelper _cache;

  // Creates the data source with the notifications services and the cache.
  RemindersLocalDataSourceImp(this._notifications, this._push, this._cache);

  // Schedules every daily reminder, or clears them when the app's notifications are off.
  @override
  Future<void> scheduleDailyReminders(ScheduleRemindersParams params) async {
    if (!await getEnabled()) {
      await _cancelReminders();
      return;
    }
    await _notifications.requestPermission();
    await _schedule(params);
  }

  // Returns whether the app's notifications are on; they are on until the user turns them off.
  @override
  Future<bool> getEnabled() async => _cache.readString(CacheKeys.appNotifications) != 'false';

  // Saves the choice, then schedules or clears the reminders and joins or leaves the news topics.
  @override
  Future<bool> setEnabled(AppNotificationsParams params) async {
    await _cache.saveString(CacheKeys.appNotifications, '${params.enabled}');
    var allowed = true;
    if (params.enabled) {
      allowed = await _notifications.requestPermission();
      await _schedule(params.reminders);
    } else {
      await _cancelReminders();
    }
    await _push.applyEnabled(params.languageCode);
    return allowed;
  }

  // Returns whether the device allows this app's notifications, without asking.
  @override
  Future<bool> areAllowed() => _notifications.areEnabled();

  // Opens this app's notification settings on the device.
  @override
  Future<void> openSettings() => _notifications.openSettings();

  // Schedules the five daily reminders with the given texts.
  Future<void> _schedule(ScheduleRemindersParams params) async {
    for (final reminder in DailyReminderModel.all) {
      await _notifications.scheduleDaily(
        id: reminder.id,
        title: params.title,
        body: params.messages[reminder.messageKey] ?? reminder.messageKey,
        hour: reminder.hour,
        minute: reminder.minute,
      );
    }
  }

  // Cancels the five daily reminders.
  Future<void> _cancelReminders() async {
    for (final reminder in DailyReminderModel.all) {
      await _notifications.cancelId(reminder.id);
    }
  }
}
