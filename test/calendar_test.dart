import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/errors/exceptions.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mishkat/features/calendar/data/models/hijri_date_model.dart';
import 'package:mishkat/features/calendar/data/models/islamic_occasion.dart';
import 'package:mishkat/features/calendar/data/models/umm_al_qura_table_model.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/data/requests_params/hijri_offset_params.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Checks the Umm al-Qura conversions and the calendar data source.
void main() {
  final table = UmmAlQuraTableModel.fromJson(
    jsonDecode(File('assets/calendar/umm_al_qura.json').readAsStringSync()) as Map<String, dynamic>,
  );

  // Creates a data source on a fixed day with empty storage.
  Future<CalendarLocalDataSourceImp> source(DateTime now) async {
    SharedPreferences.setMockInitialValues({});
    return CalendarLocalDataSourceImp(
      CacheHelper(await SharedPreferences.getInstance()),
      now: () => now,
      loadAsset: (path) => File(path).readAsString(),
    );
  }

  test('matches Umm al-Qura dates confirmed by official announcements', () {
    // 1 Jumada al-Akhirah 1446 was Monday 2 December 2024 (Saudi Supreme Court and Qatar Calendar House).
    expect(table.toHijri(DateTime(2024, 12, 1)), const HijriDateModel(year: 1446, month: 5, day: 29));
    expect(table.toHijri(DateTime(2024, 12, 2)), const HijriDateModel(year: 1446, month: 6, day: 1));
    // 1 Jumada al-Ula 1448 is Monday 12 October 2026 in the Umm al-Qura calendar.
    expect(table.toHijri(DateTime(2026, 10, 12)), const HijriDateModel(year: 1448, month: 5, day: 1));
  });

  test('every month start converts back to the first of that month', () {
    for (var year = table.firstYear; year <= table.lastYear; year++) {
      for (var month = 1; month <= 12; month++) {
        expect(table.toHijri(table.monthStart(year, month)), HijriDateModel(year: year, month: month, day: 1));
        expect(table.monthLength(year, month), inInclusiveRange(29, 30));
      }
    }
  });

  test('a Hijri month grid has one cell per day starting on the right weekday', () async {
    final data = await source(DateTime(2026, 11, 26, 9));
    final month = await data.getMonth(
      const CalendarMonthParams(mode: CalendarMode.hijri, year: 1448, month: 6, weekStart: DateTime.saturday),
    );
    expect(month.days.length, table.monthLength(1448, 6));
    expect([for (final d in month.days) d.hijri.day], List.generate(month.days.length, (i) => i + 1));
    expect(month.leadingBlanks, (month.days.first.gregorian.weekday - DateTime.saturday) % 7);
    expect(month.days.where((d) => d.isToday).single.gregorian, DateTime(2026, 11, 26));
  });

  test('a Gregorian month grid lists each day with its Hijri date', () async {
    final data = await source(DateTime(2026, 11, 26));
    final month = await data.getMonth(
      const CalendarMonthParams(mode: CalendarMode.gregorian, year: 2026, month: 11, weekStart: DateTime.sunday),
    );
    expect(month.days.length, 30);
    expect(month.days[25].hijri, table.toHijri(DateTime(2026, 11, 26)));
    expect(month.leadingBlanks, (DateTime(2026, 11, 1).weekday - DateTime.sunday) % 7);
  });

  test('the Hijri adjustment shifts every date and stays within two days', () async {
    final data = await source(DateTime(2026, 11, 26));
    final plain = (await data.getToday()).hijri;
    await data.saveHijriOffset(const HijriOffsetParams(1));
    expect((await data.getToday()).hijri, table.toHijri(DateTime(2026, 11, 27)));
    final month = await data.getMonth(
      CalendarMonthParams(mode: CalendarMode.hijri, year: plain.year, month: plain.month, weekStart: DateTime.saturday),
    );
    expect(month.days.first.hijri.day, 1);
    final start = table.monthStart(plain.year, plain.month);
    expect(month.days.first.gregorian, DateTime(start.year, start.month, start.day - 1));
    await data.saveHijriOffset(const HijriOffsetParams(9));
    expect(await data.getHijriOffset(), CalendarLocalDataSourceImp.maxOffset);
  });

  test('fixed occasions are marked on their Hijri dates', () async {
    final data = await source(DateTime(2026, 11, 26));
    final shawwal = await data.getMonth(
      const CalendarMonthParams(mode: CalendarMode.hijri, year: 1448, month: 10, weekStart: DateTime.saturday),
    );
    expect(shawwal.days.first.occasion, IslamicOccasion.eidAlFitr);
    final hijja = await data.getMonth(
      const CalendarMonthParams(mode: CalendarMode.hijri, year: 1448, month: 12, weekStart: DateTime.saturday),
    );
    expect(hijja.days[8].occasion, IslamicOccasion.arafah);
    expect(hijja.days[9].occasion, IslamicOccasion.eidAlAdha);
  });

  test('months outside the bundled table are refused and the edges stop navigation', () async {
    final data = await source(DateTime(2026, 11, 26));
    expect(
      () => data.getMonth(
        const CalendarMonthParams(mode: CalendarMode.hijri, year: 1501, month: 1, weekStart: DateTime.saturday),
      ),
      throwsA(isA<CacheException>()),
    );
    final first = await data.getMonth(
      const CalendarMonthParams(mode: CalendarMode.hijri, year: 1400, month: 1, weekStart: DateTime.saturday),
    );
    expect(first.canGoBack, isFalse);
    expect(first.canGoForward, isTrue);
  });
}
