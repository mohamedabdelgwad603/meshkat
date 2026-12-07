import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_schedule_planner.dart';
import 'package:mishkat/features/fajr_campaign/data/models/alarm_payload_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/planned_notification_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_calculator_data_source.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/data/requests_params/prayer_times_params.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

// Checks the Fajr campaign scheduling plan, tracking maths, stored models and bundled messages.
void main() {
  setUpAll(tzdata.initializeTimeZones);

  // Calculates prayer times for Cairo for the given number of days from 1 March 2026.
  List<PrayerDayModel> cairoDays(int count) {
    const cairo = PrayerLocationModel(
      latitude: 30.0444,
      longitude: 31.2357,
      countryCode: 'EG',
      nameEn: 'Cairo',
      nameAr: 'القاهرة',
      timezone: 'Africa/Cairo',
    );
    final calculator = PrayerTimesCalculatorDataSourceImp();
    return [
      for (var d = 0; d < count; d++)
        calculator.calculate(
            PrayerTimesParams(location: cairo, settings: const PrayerSettingsModel(), date: DateTime(2026, 3, 1 + d))),
    ];
  }

  final planner = FajrSchedulePlanner();
  final beforeFirstDay = DateTime.utc(2026, 2, 28, 12);
  const everything = FajrSettingsModel(
    alarmEnabled: true,
    bedtimeEnabled: true,
    prayerNotifications: {...PrayerMoment.values},
  );

  group('schedule planner', () {
    test('iOS days shrink so every combination stays within 64 pending notifications with a snooze and 5 daily reminders',
        () {
      for (final alarm in [true, false]) {
        for (final settings in [
          everything.copyWith(alarmEnabled: alarm),
          everything.copyWith(alarmEnabled: alarm, prayerLeadMinutes: 10),
          const FajrSettingsModel(alarmEnabled: true),
        ]) {
          final days = FajrSchedulePlanner.iosDaysFor(settings);
          final plan = planner.plan(settings: settings, days: cairoDays(days), now: beforeFirstDay);
          expect(plan.length + 5 + 1, lessThanOrEqualTo(64));
          expect(plan.map((p) => p.id).toSet().length, plan.length);
        }
      }
      expect(FajrSchedulePlanner.iosDaysFor(const FajrSettingsModel(alarmEnabled: true)), FajrSchedulePlanner.iosDays);
    });

    test('prayer notifications come at the time or the chosen minutes before, sunrise included', () {
      final days = cairoDays(1);
      for (final lead in FajrSettingsModel.prayerLeadOptions) {
        final plan = planner.plan(
          settings: FajrSettingsModel(prayerNotifications: {...PrayerMoment.values}, prayerLeadMinutes: lead),
          days: days,
          now: beforeFirstDay,
        );
        final prayers = plan.where((p) => p.kind == PlannedKind.prayer).toList();
        expect(prayers.length, PrayerMoment.values.length);
        for (final p in prayers) {
          expect(p.prayer!.timeIn(days.first).difference(p.when).inMinutes, lead);
        }
      }
    });

    test('older saved settings keep their prayer switches and notify at the time by default', () {
      final settings = FajrSettingsModel.fromJson({
        'prayers': ['fajr', 'isha'],
        'prayerLead': 7,
      });
      expect(settings.prayerNotifications, {PrayerMoment.fajr, PrayerMoment.isha});
      expect(settings.prayerLeadMinutes, 0);
      final back = FajrSettingsModel.fromJson(
          settings.copyWith(prayerNotifications: {PrayerMoment.sunrise}, prayerLeadMinutes: 15).toJson());
      expect(back.prayerNotifications, {PrayerMoment.sunrise});
      expect(back.prayerLeadMinutes, 15);
    });

    test('the Fajr notification is skipped when the alarm is on, and kept when it is off', () {
      final withAlarm = planner.plan(settings: everything, days: cairoDays(2), now: beforeFirstDay);
      expect(withAlarm.where((p) => p.prayer == PrayerMoment.fajr), isEmpty);
      final withoutAlarm =
          planner.plan(settings: everything.copyWith(alarmEnabled: false), days: cairoDays(2), now: beforeFirstDay);
      expect(withoutAlarm.where((p) => p.kind == PlannedKind.prayer && p.prayer == PrayerMoment.fajr).length, 2);
    });

    test('the campaign switch turns off the alarm and bedtime but keeps the prayer notifications', () {
      final plan =
          planner.plan(settings: everything.copyWith(masterEnabled: false), days: cairoDays(7), now: beforeFirstDay);
      expect(plan.where((p) => p.kind == PlannedKind.alarm || p.kind == PlannedKind.bedtime), isEmpty);
      expect(plan.where((p) => p.kind == PlannedKind.prayer && p.prayer == PrayerMoment.fajr), isNotEmpty);
      final none = planner.plan(
        settings: everything.copyWith(masterEnabled: false, prayerNotifications: {}),
        days: cairoDays(7),
        now: beforeFirstDay,
      );
      expect(none, isEmpty);
    });

    test('ids stay inside each kind range and the refresh reminder is on the last scheduled day', () {
      final days = cairoDays(FajrSchedulePlanner.androidDays);
      final plan = planner.plan(settings: everything, days: days, now: beforeFirstDay);
      for (final p in plan) {
        expect(p.id, inInclusiveRange(PlannedNotificationModel.firstId, PlannedNotificationModel.lastId));
      }
      final refresh = plan.singleWhere((p) => p.kind == PlannedKind.refresh);
      expect(refresh.dayIndex, days.length - 1);
      expect(plan.where((p) => p.kind == PlannedKind.alarm).length, FajrSchedulePlanner.androidDays);
    });

    test('a prayer notification just due is kept on reschedule so a late delivery is not lost', () {
      final days = cairoDays(2);
      const settings = FajrSettingsModel(prayerNotifications: {...PrayerMoment.values});
      final isha = days.first.isha;
      final now = isha.add(const Duration(minutes: 2));
      final plan = planner.plan(settings: settings, days: days, now: now);
      final kept = planner.recentlyDueIds(settings: settings, days: days, now: now);
      final ishaId = PlannedNotificationModel.prayerBase + PrayerMoment.values.indexOf(PrayerMoment.isha);
      expect(kept, contains(ishaId));
      expect(plan.map((p) => p.id), isNot(contains(ishaId)));
      final hoursLater = planner.recentlyDueIds(settings: settings, days: days, now: isha.add(const Duration(hours: 2)));
      expect(hoursLater, isEmpty);
    });

    test('the alarm rings the chosen minutes before Fajr and past moments are skipped', () {
      final days = cairoDays(2);
      final plan = planner.plan(
        settings: const FajrSettingsModel(alarmEnabled: true, alarmMinutesBefore: 15),
        days: days,
        now: days.first.fajr.add(const Duration(hours: 1)),
      );
      final alarms = plan.where((p) => p.kind == PlannedKind.alarm).toList();
      expect(alarms.length, 1);
      expect(days[1].fajr.difference(alarms.single.when).inMinutes, 15);
    });

    test('bedtime is Isha plus the offset, or the fixed clock time in the place timezone', () {
      final days = cairoDays(1);
      final offset = planner.plan(
        settings: const FajrSettingsModel(bedtimeEnabled: true, bedtimeOffsetMinutes: 90),
        days: days,
        now: beforeFirstDay,
      );
      expect(offset.first.when.difference(days.first.isha).inMinutes, 90);
      final fixed = planner.plan(
        settings: const FajrSettingsModel(
            bedtimeEnabled: true, bedtimeMode: BedtimeMode.fixedTime, bedtimeHour: 22, bedtimeMinute: 30),
        days: days,
        now: beforeFirstDay,
      );
      final when = fixed.first.when.toUtc().add(const Duration(hours: 2));
      expect((when.hour, when.minute), (22, 30));
    });
  });

  group('tracking', () {
    FajrTrackingModel withDays(List<String> days, {DateTime? start}) =>
        FajrTrackingModel(prayedDays: days.toSet(), challengeStart: start);

    test('current streak counts back from today, or from yesterday while today is open', () {
      final t = withDays(['2026-03-08', '2026-03-09', '2026-03-10']);
      expect(t.currentStreak(DateTime(2026, 3, 10)), 3);
      expect(t.currentStreak(DateTime(2026, 3, 11)), 3);
      expect(t.currentStreak(DateTime(2026, 3, 12)), 0);
    });

    test('longest streak and month stats', () {
      final t = withDays(['2026-03-01', '2026-03-02', '2026-03-05', '2026-03-06', '2026-03-07']);
      expect(t.longestStreak, 3);
      expect(t.monthStats(DateTime(2026, 3, 10)), (5, 10));
    });

    test('streaks cross month and DST boundaries', () {
      final t = withDays(['2026-03-28', '2026-03-29', '2026-03-30', '2026-03-31', '2026-04-01']);
      expect(t.longestStreak, 5);
      expect(t.currentStreak(DateTime(2026, 4, 1)), 5);
    });

    test('the 40-day challenge fills, notices a missed day and completes', () {
      final start = DateTime(2026, 3, 1);
      final partial = withDays(['2026-03-01', '2026-03-03'], start: start);
      expect(partial.challengeDone, 2);
      expect(partial.challengeDayOf(DateTime(2026, 3, 4)), 4);
      expect(partial.missedChallengeDay(DateTime(2026, 3, 4)), isTrue);
      expect(partial.challengeCompleted, isFalse);
      final all = [for (var i = 0; i < 40; i++) FajrTrackingModel.keyOf(DateTime(2026, 3, 1 + i))];
      final done = withDays(all, start: start);
      expect(done.challengeCompleted, isTrue);
      expect(done.challengeDayOf(DateTime(2026, 4, 10)), isNull);
    });
  });

  test('settings and alarm payload survive a round trip; bad values fall back', () {
    final settings = everything.copyWith(alarmMinutesBefore: 30, sound: AlarmSound.classic, autoStopMinutes: 15);
    expect(FajrSettingsModel.fromJson(settings.toJson()), settings);
    expect(FajrSettingsModel.fromJson({'before': 7, 'autoStop': 99}).alarmMinutesBefore, 0);
    const payload = AlarmPayloadModel(id: 2003, sound: 'fajr_gentle', vibrate: false, timeoutMinutes: 5);
    final decoded = AlarmPayloadModel.decode(payload.encode())!;
    expect((decoded.id, decoded.sound, decoded.vibrate, decoded.timeoutMinutes, decoded.snoozed),
        (2003, 'fajr_gentle', false, 5, false));
    expect(AlarmPayloadModel.decode('{"type":"other"}'), isNull);
    expect(AlarmPayloadModel.decode('not json'), isNull);
  });

  test('every bundled verse is the exact mushaf text of its ayah, marks included, and every entry is marked for review', () {
    final messages = jsonDecode(File('assets/fajr/messages.json').readAsStringSync()) as Map<String, dynamic>;
    final hafs = jsonDecode(File('assets/quran/hafs_v18.json').readAsStringSync()) as Map<String, dynamic>;
    for (final item in messages['messages'] as List<dynamic>) {
      final m = item as Map<String, dynamic>;
      expect(m['needs_review'], isTrue, reason: m['text'] as String);
      if (m['type'] != 'verse') continue;
      final parts = (m['ayah'] as String).split(':');
      final mushaf =
          ((hafs[parts[0]] as List<dynamic>)[int.parse(parts[1]) - 1] as Map<String, dynamic>)['text'] as String;
      expect(m['text'], mushaf, reason: m['ayah'] as String);
    }
  });
}
