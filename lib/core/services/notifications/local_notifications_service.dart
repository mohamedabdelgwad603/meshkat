import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mishkat/config/themes/color_manager.dart';
import 'package:mishkat/core/services/notifications/notification_requests.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Wraps the local notifications plugin so features can schedule reminders without plugin types.
class LocalNotificationsService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final StreamController<NotificationTap> _taps = StreamController<NotificationTap>.broadcast();

  // Action button ids and iOS categories shared with the features that handle them.
  static const String snoozeAction = 'snooze';
  static const String enableFajrAlarmAction = 'enable_fajr_alarm';
  static const String _alarmCategory = 'fajr_alarm';
  static const String _bedtimeCategory = 'fajr_bedtime';

  // Android channels of the one-time notifications.
  static const Map<OneShotChannel, (String, String)> _oneShotChannels = {
    OneShotChannel.bedtime: ('fajr_bedtime', 'Bedtime reminder'),
    OneShotChannel.prayer: ('prayer_times', 'Prayer times'),
    OneShotChannel.sunrise: ('prayer_sunrise', 'Sunrise'),
    OneShotChannel.refresh: ('schedule_refresh', 'Schedule refresh'),
    OneShotChannel.ramadan: ('ramadan_countdown', 'Ramadan countdown'),
  };

  // Birdsong of the sunrise notification, bundled as res/raw/sunrise_birds.m4a on Android and sunrise_birds.caf on iOS.
  static const String sunriseSound = 'sunrise_birds';

  // Test channel that briefly gave prayers a custom sound; removed so prayers keep the system sound.
  static const String _oldPrayerSoundChannelId = 'prayer_times_sound';

  static const String _channelId = 'daily_reminders';
  static const String _channelName = 'Daily reminders';
  static const String _channelDescription = 'Daily dhikr and Quran reminders';

  // Channel used for messages sent from Firebase; its id is also set in AndroidManifest.xml.
  static const String pushChannelId = 'announcements';
  static const String _pushChannelName = 'Announcements';
  static const String _pushChannelDescription = 'News and messages from Mishkat';

  // Loads the time zone database, sets the device zone and initializes the plugin with tap and action handlers.
  Future<void> init({
    DidReceiveBackgroundNotificationResponseCallback? onBackgroundAction,
    String snoozeLabel = 'Snooze 5 min',
    String enableAlarmLabel = 'Set the Fajr alarm',
  }) async {
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('LocalNotificationsService: could not resolve local time zone: $e');
    }
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            DarwinNotificationCategory(_alarmCategory,
                actions: [DarwinNotificationAction.plain(snoozeAction, snoozeLabel)]),
            DarwinNotificationCategory(
              _bedtimeCategory,
              actions: [DarwinNotificationAction.plain(enableFajrAlarmAction, enableAlarmLabel)],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _taps.add(NotificationTap(actionId: response.actionId, payload: response.payload)),
      onDidReceiveBackgroundNotificationResponse: onBackgroundAction,
    );
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(const AndroidNotificationChannel(
      pushChannelId,
      _pushChannelName,
      description: _pushChannelDescription,
      importance: Importance.high,
    ));
    await android?.deleteNotificationChannel(channelId: _oldPrayerSoundChannelId);
  }

  // Asks the user for permission to show notifications and returns whether it was granted.
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  // Schedules a notification that repeats every day at the given time.
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOf(hour, minute),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          color: ColorsManager.secondry,
          visibility: NotificationVisibility.public,
          category: AndroidNotificationCategory.reminder,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Shows a notification right away on the announcements channel.
  Future<void> showNow({required int id, required String title, required String body}) {
    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          pushChannelId,
          _pushChannelName,
          channelDescription: _pushChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          color: ColorsManager.secondry,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentBanner: true, presentList: true, presentSound: true),
      ),
    );
  }

  // Emits every notification or action button tapped while the app is running.
  Stream<NotificationTap> get taps => _taps.stream;

  // Returns the notification that launched the app, if any.
  Future<NotificationTap?> launchTap() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (details == null || !details.didNotificationLaunchApp || response == null) return null;
    return NotificationTap(actionId: response.actionId, payload: response.payload);
  }

  // Opens this app's notification settings on the device.
  Future<void> openSettings() async {
    try {
      await const MethodChannel('mishkat/settings').invokeMethod<bool>('openNotificationSettings');
    } on MissingPluginException catch (e) {
      debugPrint('LocalNotificationsService: could not open notification settings: $e');
    }
  }

  // Tells whether notifications are allowed for the app at the system level.
  Future<bool> areEnabled() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.areNotificationsEnabled() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return (await ios?.checkPermissions())?.isEnabled ?? false;
  }

  // Tells whether exact timing is allowed; always true outside Android.
  Future<bool> canScheduleExact() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.canScheduleExactNotifications() ?? false;
  }

  // Opens the Android screen where the user allows exact alarms and returns whether they are allowed.
  Future<bool> requestExactAlarms() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.requestExactAlarmsPermission() ?? false;
  }

  // Schedules a ringing alarm notification at an exact moment when allowed.
  Future<void> scheduleAlarm(AlarmNotificationRequest request, {required bool exact}) {
    final channelId = 'fajr_alarm_${request.sound}_${request.vibrate ? 'vib' : 'quiet'}';
    return _plugin.zonedSchedule(
      id: request.id,
      title: request.title,
      body: request.body,
      payload: request.payload,
      scheduledDate: tz.TZDateTime.from(request.when.toUtc(), tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Fajr alarm',
          channelDescription: 'Wakes you up for Fajr',
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          sound: RawResourceAndroidNotificationSound(request.sound),
          enableVibration: request.vibrate,
          vibrationPattern: request.vibrate ? Int64List.fromList([0, 800, 600, 800]) : null,
          additionalFlags: Int32List.fromList([_flagInsistent]),
          ongoing: true,
          autoCancel: false,
          timeoutAfter: request.timeoutMinutes * 60 * 1000,
          visibility: NotificationVisibility.public,
          color: ColorsManager.secondry,
          actions: [
            if (request.snoozeLabel != null)
              AndroidNotificationAction(snoozeAction, request.snoozeLabel!, cancelNotification: true),
          ],
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: true,
          sound: '${request.sound}.caf',
          interruptionLevel: InterruptionLevel.timeSensitive,
          categoryIdentifier: request.snoozeLabel == null ? null : _alarmCategory,
        ),
      ),
      androidScheduleMode: exact ? AndroidScheduleMode.alarmClock : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Schedules a notification shown once at the given moment.
  Future<void> scheduleOneShot(OneShotNotificationRequest request, {required bool exact}) {
    return _plugin.zonedSchedule(
      id: request.id,
      title: request.title,
      body: request.body,
      payload: request.payload,
      scheduledDate: tz.TZDateTime.from(request.when.toUtc(), tz.UTC),
      notificationDetails: oneShotDetails(request),
      androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Builds the platform details of a one-time notification: its own Android channel with the default sound, and the default sound on iOS.
  @visibleForTesting
  static NotificationDetails oneShotDetails(OneShotNotificationRequest request) {
    final (channelId, channelName) = _oneShotChannels[request.channel]!;
    final hasAction = request.actionId != null && request.actionLabel != null;
    final isSunrise = request.channel == OneShotChannel.sunrise;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        sound: isSunrise ? const RawResourceAndroidNotificationSound(sunriseSound) : null,
        enableVibration: true,
        color: ColorsManager.secondry,
        visibility: NotificationVisibility.public,
        category: AndroidNotificationCategory.reminder,
        actions: [if (hasAction) AndroidNotificationAction(request.actionId!, request.actionLabel!)],
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
        sound: isSunrise ? '$sunriseSound.caf' : null,
        categoryIdentifier: hasAction && request.actionId == enableFajrAlarmAction ? _bedtimeCategory : null,
      ),
    );
  }

  // Cancels one scheduled or shown notification.
  Future<void> cancelId(int id) => _plugin.cancel(id: id);

  // Cancels every pending notification whose id lies in the given inclusive range, except the given ids.
  Future<void> cancelIdRange(int from, int to, {Set<int> except = const {}}) async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id >= from && request.id <= to && !except.contains(request.id)) await _plugin.cancel(id: request.id);
    }
  }

  // Android flag that keeps repeating the notification sound until the user acts.
  static const int _flagInsistent = 4;

  // Returns the next moment the given time of day occurs in the device time zone.
  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) scheduled = scheduled.add(const Duration(days: 1));
    return scheduled;
  }
}
