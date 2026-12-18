import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/notification_requests.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/alarm_kit_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_campaign_local_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_schedule_planner.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/lock_screen_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/models/alarm_payload_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_message_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_notification_texts_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_status_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/planned_notification_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:mishkat/features/prayer_times/data/requests_params/prayer_times_params.dart';
import 'package:mishkat/features/prayer_times/domain/repo/prayer_times_repo.dart';

// Implementation of FajrCampaignRepo that keeps everything on the device.
class FajrCampaignRepoImp implements FajrCampaignRepo {
  final FajrCampaignLocalDataSource _local;
  final LocalNotificationsService _notifications;
  final AlarmKitDataSource _alarmKit;
  final LockScreenDataSource _lockScreen;
  final PrayerTimesRepo _prayerTimes;
  final FajrSchedulePlanner _planner;
  Future<int>? _syncRunning;
  Future<int>? _syncQueued;

  // Minutes between a snooze and the alarm ringing again.
  static const int snoozeMinutes = 5;

  // Creates the repository with its data sources and the prayer-times repository.
  FajrCampaignRepoImp(
      this._local, this._notifications, this._alarmKit, this._lockScreen, this._prayerTimes, this._planner);

  // Returns the saved settings.
  @override
  FajrSettingsModel getSettings() => _local.getSettings();

  // Saves the settings and reschedules every campaign notification.
  @override
  Future<Either<Failure, FajrSettingsModel>> saveSettings(FajrSettingsModel settings) => safeExecute(request: () async {
        await _local.saveSettings(settings);
        await _sync();
        return settings;
      });

  // Saves translated notification texts and reschedules so new notifications use them.
  @override
  Future<Either<Failure, Unit>> saveTexts(FajrNotificationTextsModel texts) => safeExecute(request: () async {
        await _local.saveTexts(texts);
        await _sync();
        return unit;
      });

  // Cancels every campaign notification and alarm, then schedules the enabled ones for the coming days.
  @override
  Future<Either<Failure, int>> sync() => safeExecute(request: _sync);

  // Returns what the platform currently allows.
  @override
  Future<Either<Failure, FajrStatusModel>> getStatus() => safeExecute(
      request: () async => FajrStatusModel(
            notificationsEnabled: await _notifications.areEnabled(),
            exactAlarmsAllowed: await _notifications.canScheduleExact(),
            alarmKitAvailable: await _alarmKit.isAvailable(),
            hasLocation: _prayerTimes.getSavedLocation() != null,
            isIos: defaultTargetPlatform == TargetPlatform.iOS,
          ));

  // Asks for notification permission and returns whether it was granted.
  @override
  Future<bool> requestNotificationPermission() => _notifications.requestPermission();

  // Opens the screen where Android exact alarms are allowed and returns whether they are.
  @override
  Future<bool> requestExactAlarms() => _notifications.requestExactAlarms();

  // Asks for AlarmKit permission on iOS 26 and later and returns whether it was granted.
  @override
  Future<bool> requestAlarmKitPermission() async {
    try {
      return await _alarmKit.requestAuthorization();
    } catch (_) {
      return false;
    }
  }

  // Opens the app's page in the system settings.
  @override
  Future<void> openSystemSettings() => Geolocator.openAppSettings();

  // Reschedules the alarm once, five minutes from now, unless it was already snoozed.
  @override
  Future<Either<Failure, Unit>> snooze(String? payload) => safeExecute(request: () async {
        final alarm = AlarmPayloadModel.decode(payload);
        if (alarm == null || alarm.snoozed) return unit;
        await _notifications.cancelId(alarm.id);
        final texts = _local.getTexts();
        final snoozed = AlarmPayloadModel(
          id: PlannedNotificationModel.snoozeId,
          sound: alarm.sound,
          vibrate: alarm.vibrate,
          timeoutMinutes: alarm.timeoutMinutes,
          snoozed: true,
        );
        await _notifications.scheduleAlarm(
          AlarmNotificationRequest(
            id: snoozed.id,
            title: texts.alarmTitle,
            body: texts.alarmBody,
            when: DateTime.now().add(const Duration(minutes: snoozeMinutes)),
            sound: alarm.sound,
            vibrate: alarm.vibrate,
            timeoutMinutes: alarm.timeoutMinutes,
            payload: snoozed.encode(),
          ),
          exact: await _notifications.canScheduleExact(),
        );
        return unit;
      });

  // Turns on the Fajr alarm from the bedtime reminder's button and schedules it.
  @override
  Future<Either<Failure, Unit>> enableAlarmFromReminder() => safeExecute(request: () async {
        await _local.saveSettings(_local.getSettings().copyWith(masterEnabled: true, alarmEnabled: true));
        await _sync();
        return unit;
      });

  // Silences the ringing alarm with the given notification id.
  @override
  Future<void> stopAlarm(int id) => _notifications.cancelId(id);

  // Lets the alarm screen show over the lock screen while it is open.
  @override
  Future<void> showOverLockScreen(bool enabled) => _lockScreen.showOverLockScreen(enabled);

  // Returns the prayed days and the challenge.
  @override
  FajrTrackingModel getTracking() => _local.getTracking();

  // Marks or unmarks Fajr as prayed on the given date and returns the new tracking.
  @override
  Future<Either<Failure, FajrTrackingModel>> setPrayed(DateTime date, bool prayed) => safeExecute(request: () async {
        final tracking = _local.getTracking();
        final days = {...tracking.prayedDays};
        prayed ? days.add(FajrTrackingModel.keyOf(date)) : days.remove(FajrTrackingModel.keyOf(date));
        final updated = tracking.copyWith(prayedDays: days);
        await _local.saveTracking(updated);
        return updated;
      });

  // Starts the 40-day challenge on the given date, replacing any running one.
  @override
  Future<Either<Failure, FajrTrackingModel>> startChallenge(DateTime date) => safeExecute(request: () async {
        final updated = _local.getTracking().copyWith(challengeStart: DateTime(date.year, date.month, date.day));
        await _local.saveTracking(updated);
        return updated;
      });

  // Returns today's date at the prayer-times location, the day a Fajr belongs to.
  @override
  DateTime today() {
    final location = _prayerTimes.getSavedLocation();
    if (location != null) return _prayerTimes.todayAt(location);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // Returns the bundled verses and hadiths about Fajr.
  @override
  Future<Either<Failure, FajrMessagesModel>> getMessages() => safeExecute(request: _local.getMessages);

  // Runs one reschedule at a time; calls made while one runs share a single rerun afterwards, so the latest settings always win.
  Future<int> _sync() {
    final running = _syncRunning;
    if (running == null) return _syncRunning = _runSync().whenComplete(() => _syncRunning = null);
    return _syncQueued ??= running.then((_) => 0, onError: (_) => 0).then((_) {
      _syncQueued = null;
      return _sync();
    });
  }

  // Cancels the campaign notifications except those just due and maybe delivered late, schedules the enabled ones, and returns how many were set.
  Future<int> _runSync() async {
    final useAlarmKit = await _alarmKit.isAvailable();
    if (useAlarmKit) await _alarmKit.cancelAll();
    final settings = _local.getSettings();
    final location = _prayerTimes.getSavedLocation();
    if (location == null || !settings.anyEnabled) {
      await _notifications.cancelIdRange(PlannedNotificationModel.firstId, PlannedNotificationModel.lastId);
      return 0;
    }
    final prayerSettings = _prayerTimes.getSettings();
    final today = _prayerTimes.todayAt(location);
    final dayCount = defaultTargetPlatform == TargetPlatform.iOS
        ? FajrSchedulePlanner.iosDaysFor(settings)
        : FajrSchedulePlanner.androidDays;
    final days = <PrayerDayModel>[];
    for (var d = 0; d < dayCount; d++) {
      final params = PrayerTimesParams(
        location: location,
        settings: prayerSettings,
        date: DateTime(today.year, today.month, today.day + d),
      );
      _prayerTimes.calculateDay(params).fold((_) {}, days.add);
    }
    final now = DateTime.now();
    final planned = _planner.plan(settings: settings, days: days, now: now);
    await _notifications.cancelIdRange(
      PlannedNotificationModel.firstId,
      PlannedNotificationModel.lastId,
      except: _planner.recentlyDueIds(settings: settings, days: days, now: now),
    );
    final exact = await _notifications.canScheduleExact();
    final texts = _local.getTexts();
    for (final item in planned) {
      await _schedule(item, settings, texts, exact, useAlarmKit);
    }
    return planned.length;
  }

  // Sets one planned notification, using AlarmKit for the alarm when available and falling back to a notification.
  Future<void> _schedule(
    PlannedNotificationModel item,
    FajrSettingsModel settings,
    FajrNotificationTextsModel texts,
    bool exact,
    bool useAlarmKit,
  ) async {
    switch (item.kind) {
      case PlannedKind.alarm:
        if (useAlarmKit) {
          try {
            await _alarmKit.schedule(
              id: item.id,
              when: item.when,
              title: texts.alarmTitle,
              stopLabel: texts.stopLabel,
              sound: settings.sound.fileName,
            );
            return;
          } catch (e) {
            debugPrint('FajrCampaign: AlarmKit failed, using a notification: $e');
          }
        }
        final payload = AlarmPayloadModel(
          id: item.id,
          sound: settings.sound.fileName,
          vibrate: settings.vibrate,
          timeoutMinutes: settings.autoStopMinutes,
        );
        await _notifications.scheduleAlarm(
          AlarmNotificationRequest(
            id: item.id,
            title: texts.alarmTitle,
            body: texts.alarmBody,
            when: item.when,
            sound: settings.sound.fileName,
            vibrate: settings.vibrate,
            timeoutMinutes: settings.autoStopMinutes,
            snoozeLabel: settings.snoozeEnabled ? texts.snoozeLabel : null,
            payload: payload.encode(),
          ),
          exact: exact,
        );
      case PlannedKind.bedtime:
        await _notifications.scheduleOneShot(
          OneShotNotificationRequest(
            id: item.id,
            title: texts.bedtimeTitle,
            body: texts.bedtimeBody,
            when: item.when,
            channel: OneShotChannel.bedtime,
            actionId: settings.alarmEnabled ? null : LocalNotificationsService.enableFajrAlarmAction,
            actionLabel: settings.alarmEnabled ? null : texts.enableAlarmLabel,
          ),
          exact: exact,
        );
      case PlannedKind.prayer:
        final lead = settings.prayerLeadMinutes;
        await _notifications.scheduleOneShot(
          OneShotNotificationRequest(
            id: item.id,
            title: lead == 0 ? texts.titleAt(item.prayer!) : texts.preTitleFor(item.prayer!),
            body: lead == 0 ? texts.bodyAt(item.prayer!) : '',
            when: item.when,
            channel: item.prayer == PrayerMoment.sunrise ? OneShotChannel.sunrise : OneShotChannel.prayer,
          ),
          exact: exact,
        );
      case PlannedKind.refresh:
        await _notifications.scheduleOneShot(
          OneShotNotificationRequest(
            id: item.id,
            title: texts.refreshTitle,
            body: texts.refreshBody,
            when: item.when,
            channel: OneShotChannel.refresh,
          ),
          exact: false,
        );
    }
  }
}
