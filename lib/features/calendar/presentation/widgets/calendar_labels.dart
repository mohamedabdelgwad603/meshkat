import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/calendar/data/models/hijri_date_model.dart';

// Returns the translation key of a Hijri month's name.
String hijriMonthKey(int month) => 'hijriMonth$month';

// Returns the translation key of a weekday's short name, using DateTime weekday numbers.
String weekdayShortKey(int weekday) => const [
      TextManager.weekdayMon,
      TextManager.weekdayTue,
      TextManager.weekdayWed,
      TextManager.weekdayThu,
      TextManager.weekdayFri,
      TextManager.weekdaySat,
      TextManager.weekdaySun,
    ][weekday - 1];

// Returns the weekday the calendar's weeks start on: Saturday in Arabic, Sunday in English.
int calendarWeekStart(BuildContext context) =>
    context.locale.languageCode == 'ar' ? DateTime.saturday : DateTime.sunday;

// Formats a Hijri date as day, month name, year and era, with localized digits.
String formatHijriDate(BuildContext context, HijriDateModel date) => localizedDigits(
      context,
      '${date.day} ${hijriMonthKey(date.month).tr(context: context)} ${date.year} '
      '${TextManager.calendarHijriSuffix.tr(context: context)}',
    );

// Formats a Gregorian date as day, month name and year, with localized digits.
String formatGregorianDate(BuildContext context, DateTime date) => localizedDigits(
      context,
      '${DateFormat.yMMMMd(context.locale.languageCode).format(date)} '
      '${TextManager.calendarGregorianSuffix.tr(context: context)}',
    );

// Returns the full weekday name of a date.
String weekdayName(BuildContext context, DateTime date) => DateFormat.EEEE(context.locale.languageCode).format(date);

// Returns a Gregorian month name and year, with localized digits.
String gregorianMonthTitle(BuildContext context, int year, int month) =>
    localizedDigits(context, DateFormat.yMMMM(context.locale.languageCode).format(DateTime(year, month)));

// Returns a Hijri month name and year with its era, with localized digits.
String hijriMonthTitle(BuildContext context, int year, int month) => localizedDigits(
      context,
      '${hijriMonthKey(month).tr(context: context)} $year ${TextManager.calendarHijriSuffix.tr(context: context)}',
    );
