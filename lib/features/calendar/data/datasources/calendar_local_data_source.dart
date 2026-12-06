import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mishkat/core/errors/exceptions.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/utills/assets_manager.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/calendar/data/models/calendar_day_model.dart';
import 'package:mishkat/features/calendar/data/models/calendar_month_model.dart';
import 'package:mishkat/features/calendar/data/models/islamic_occasion.dart';
import 'package:mishkat/features/calendar/data/models/ramadan_countdown_model.dart';
import 'package:mishkat/features/calendar/data/models/ramadan_reminder_day_model.dart';
import 'package:mishkat/features/calendar/data/models/umm_al_qura_table_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/data/requests_params/hijri_offset_params.dart';

// Builds calendar days and months from the bundled Umm al-Qura table and the saved Hijri adjustment.
abstract class CalendarLocalDataSource {
  // Returns today's Gregorian and Hijri dates.
  Future<CalendarDayModel> getToday();

  // Returns the requested month laid out for a week grid.
  Future<CalendarMonthModel> getMonth(CalendarMonthParams params);

  // Returns the saved Hijri adjustment in days.
  Future<int> getHijriOffset();

  // Returns the days left until the coming Ramadan and whether its countdown shows today.
  Future<RamadanCountdownModel> getRamadanCountdown();

  // Saves the Hijri adjustment in days.
  Future<void> saveHijriOffset(HijriOffsetParams params);

  // Returns the coming days, from today, on which the Ramadan countdown shows, with the days left on each.
  Future<List<RamadanReminderDayModel>> getRamadanReminderDays(int count);
}

// Asset and local-storage implementation of CalendarLocalDataSource.
class CalendarLocalDataSourceImp implements CalendarLocalDataSource {
  // The largest adjustment allowed in either direction.
  static const int maxOffset = 2;

  final CacheHelper _cache;
  final DateTime Function() _now;
  final Future<String> Function(String path) _loadAsset;
  UmmAlQuraTableModel? _table;

  // Creates the data source; clock and asset loader can be replaced in tests.
  CalendarLocalDataSourceImp(this._cache, {DateTime Function()? now, Future<String> Function(String path)? loadAsset})
      : _now = now ?? DateTime.now,
        _loadAsset = loadAsset ?? rootBundle.loadString;

  // Returns today's Gregorian and Hijri dates.
  @override
  Future<CalendarDayModel> getToday() async {
    final table = await _loadTable();
    final today = _dateOnly(_now());
    return _day(table, today, today, _offset());
  }

  // Returns the requested month laid out for a week grid.
  @override
  Future<CalendarMonthModel> getMonth(CalendarMonthParams params) async {
    final table = await _loadTable();
    final offset = _offset();
    final today = _dateOnly(_now());
    final List<DateTime> dates;
    final bool canGoBack;
    final bool canGoForward;
    if (params.mode == CalendarMode.hijri) {
      if (!table.coversMonth(params.year, params.month)) throw const CacheException(TextManager.calendarOutOfRange);
      final start = table.monthStart(params.year, params.month).subtract(Duration(days: offset));
      final length = table.monthLength(params.year, params.month);
      dates = [for (var i = 0; i < length; i++) DateTime(start.year, start.month, start.day + i)];
      canGoBack = table.coversMonth(params.year, params.month - 1);
      canGoForward = table.coversMonth(params.year, params.month + 1);
    } else {
      final length = DateTime(params.year, params.month + 1, 0).day;
      dates = [for (var d = 1; d <= length; d++) DateTime(params.year, params.month, d)];
      if (!_covers(table, dates.first, offset) || !_covers(table, dates.last, offset)) {
        throw const CacheException(TextManager.calendarOutOfRange);
      }
      canGoBack = _covers(table, DateTime(params.year, params.month - 1, 1), offset);
      canGoForward = _covers(table, DateTime(params.year, params.month + 2, 0), offset);
    }
    return CalendarMonthModel(
      mode: params.mode,
      year: params.year,
      month: params.month,
      days: [for (final date in dates) _day(table, date, today, offset)],
      leadingBlanks: (dates.first.weekday - params.weekStart) % 7,
      canGoBack: canGoBack,
      canGoForward: canGoForward,
    );
  }

  // Returns the saved Hijri adjustment in days.
  @override
  Future<int> getHijriOffset() async => _offset();

  // Returns the days left until the coming Ramadan; it shows from Jumada al-Akhirah until Ramadan begins.
  @override
  Future<RamadanCountdownModel> getRamadanCountdown() async {
    final table = await _loadTable();
    final offset = _offset();
    final today = _dateOnly(_now());
    final hijri = _day(table, today, today, offset).hijri;
    final year = hijri.month < 9 ? hijri.year : hijri.year + 1;
    if (!table.coversMonth(year, 9)) throw const CacheException(TextManager.calendarOutOfRange);
    final start = table.monthStart(year, 9);
    final firstDay = DateTime(start.year, start.month, start.day - offset);
    final daysLeft = DateTime.utc(firstDay.year, firstDay.month, firstDay.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
    return RamadanCountdownModel(
      hijriYear: year,
      firstDay: firstDay,
      daysLeft: daysLeft,
      visible: hijri.month >= RamadanCountdownModel.firstShownMonth && hijri.month < 9 && daysLeft > 0,
    );
  }

  // Returns the coming days, from today, on which the Ramadan countdown shows, with the days left on each.
  @override
  Future<List<RamadanReminderDayModel>> getRamadanReminderDays(int count) async {
    final table = await _loadTable();
    final offset = _offset();
    final today = _dateOnly(_now());
    final days = <RamadanReminderDayModel>[];
    for (var i = 0; i < count; i++) {
      final date = DateTime(today.year, today.month, today.day + i);
      if (!_covers(table, date, offset)) break;
      final hijri = _day(table, date, today, offset).hijri;
      if (hijri.month < RamadanCountdownModel.firstShownMonth || hijri.month >= 9) continue;
      if (!table.coversMonth(hijri.year, 9)) break;
      final start = table.monthStart(hijri.year, 9);
      final firstDay = DateTime(start.year, start.month, start.day - offset);
      final daysLeft = DateTime.utc(firstDay.year, firstDay.month, firstDay.day)
          .difference(DateTime.utc(date.year, date.month, date.day))
          .inDays;
      if (daysLeft > 0) days.add(RamadanReminderDayModel(date: date, daysLeft: daysLeft));
    }
    return days;
  }

  // Saves the Hijri adjustment in days, kept within the allowed range.
  @override
  Future<void> saveHijriOffset(HijriOffsetParams params) =>
      _cache.saveString(CacheKeys.hijriOffset, '${params.days.clamp(-maxOffset, maxOffset)}');

  // Reads the saved adjustment, or zero when none is saved.
  int _offset() => (int.tryParse(_cache.readString(CacheKeys.hijriOffset) ?? '') ?? 0).clamp(-maxOffset, maxOffset);

  // Builds one day with its Hijri date shifted by the adjustment.
  CalendarDayModel _day(UmmAlQuraTableModel table, DateTime date, DateTime today, int offset) {
    final shifted = DateTime(date.year, date.month, date.day + offset);
    if (!table.covers(shifted)) throw const CacheException(TextManager.calendarOutOfRange);
    final hijri = table.toHijri(shifted);
    return CalendarDayModel(gregorian: date, hijri: hijri, isToday: date == today, occasion: IslamicOccasion.on(hijri));
  }

  // Tells whether the Gregorian date, shifted by the adjustment, is inside the table.
  bool _covers(UmmAlQuraTableModel table, DateTime date, int offset) =>
      table.covers(DateTime(date.year, date.month, date.day + offset));

  // Loads the bundled table once.
  Future<UmmAlQuraTableModel> _loadTable() async => _table ??=
      UmmAlQuraTableModel.fromJson(jsonDecode(await _loadAsset(AssetsManager.ummAlQura)) as Map<String, dynamic>);

  // Drops the time of day from a date.
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
