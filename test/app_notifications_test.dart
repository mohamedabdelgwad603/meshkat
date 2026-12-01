import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/push_notifications_service.dart';
import 'package:mishkat/features/reminders/data/datasources/reminders_local_data_source.dart';
import 'package:mishkat/features/reminders/data/requests_params/app_notifications_params.dart';
import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Records scheduled and cancelled reminders instead of touching the device.
class _FakeLocal implements LocalNotificationsService {
  final scheduled = <int>[];
  final cancelled = <int>[];
  bool allow = true;

  // Returns the permission answer set by the test.
  @override
  Future<bool> requestPermission() async => allow;

  // Records the scheduled id.
  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async =>
      scheduled.add(id);

  // Records the cancelled id.
  @override
  Future<void> cancelId(int id) async => cancelled.add(id);

  // Returns the permission answer set by the test without asking.
  @override
  Future<bool> areEnabled() async => allow;

  // Not used by these tests.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Records which language the news topics were synced for.
class _FakePush implements PushNotificationsService {
  final applied = <String>[];

  // Records the call.
  @override
  Future<void> applyEnabled(String languageCode) async => applied.add(languageCode);

  // Not used by these tests.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// Checks the switch that turns the app's own notifications on and off.
void main() {
  const texts = ScheduleRemindersParams(title: 'Mishkat', messages: {});

  // Creates the data source over empty storage with fake services.
  Future<(RemindersLocalDataSourceImp, _FakeLocal, _FakePush)> source() async {
    SharedPreferences.setMockInitialValues({});
    final local = _FakeLocal();
    final push = _FakePush();
    return (RemindersLocalDataSourceImp(local, push, CacheHelper(await SharedPreferences.getInstance())), local, push);
  }

  test('notifications are on by default and the daily reminders are scheduled', () async {
    final (data, local, _) = await source();
    expect(await data.getEnabled(), isTrue);
    await data.scheduleDailyReminders(texts);
    expect(local.scheduled, [1001, 1002, 1003, 1004, 1005]);
  });

  test('turning them off cancels the reminders, leaves the news topics and stays off', () async {
    final (data, local, push) = await source();
    await data.setEnabled(const AppNotificationsParams(enabled: false, languageCode: 'fr', reminders: texts));
    expect(await data.getEnabled(), isFalse);
    expect(local.cancelled, [1001, 1002, 1003, 1004, 1005]);
    expect(push.applied, ['fr']);
    await data.scheduleDailyReminders(texts);
    expect(local.scheduled, isEmpty, reason: 'a language change must not bring the reminders back');
  });

  test('turning them on schedules the reminders and reports when the device blocks notifications', () async {
    final (data, local, push) = await source();
    local.allow = false;
    final allowed =
        await data.setEnabled(const AppNotificationsParams(enabled: true, languageCode: 'ar', reminders: texts));
    expect(allowed, isFalse);
    expect(local.scheduled, [1001, 1002, 1003, 1004, 1005]);
    expect(push.applied, ['ar']);
  });

  test('the device permission is read without asking', () async {
    final (data, local, _) = await source();
    local.allow = false;
    expect(await data.areAllowed(), isFalse);
    local.allow = true;
    expect(await data.areAllowed(), isTrue);
  });

  test('every language other than Arabic follows the English news topic', () {
    expect(PushNotificationsService.topicFor('ar'), 'ar');
    expect(PushNotificationsService.topicFor('en'), 'en');
    expect(PushNotificationsService.topicFor('fr'), 'en');
    expect(PushNotificationsService.topicFor('he'), 'en');
  });
}
