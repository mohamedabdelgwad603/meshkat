import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:mishkat/core/utills/functions/localized_digits.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';

// Returns the translation key of a prayer's name.
String prayerNameKey(DailyPrayer prayer) {
  switch (prayer) {
    case DailyPrayer.fajr:
      return TextManager.prayerFajr;
    case DailyPrayer.dhuhr:
      return TextManager.prayerDhuhr;
    case DailyPrayer.asr:
      return TextManager.prayerAsr;
    case DailyPrayer.maghrib:
      return TextManager.prayerMaghrib;
    case DailyPrayer.isha:
      return TextManager.prayerIsha;
  }
}

// Formats a wall-clock time in the current language, such as 4:32 AM or ٤:٣٢ ص.
String formatPrayerTime(BuildContext context, DateTime time) => DateFormat.jm(context.locale.languageCode).format(time);

// Formats a duration as hours, minutes and seconds with the current language's digits.
String formatCountdown(BuildContext context, Duration remaining) {
  final safe = remaining.isNegative ? Duration.zero : remaining;
  String two(int n) => n.toString().padLeft(2, '0');
  final text = '${two(safe.inHours)}:${two(safe.inMinutes % 60)}:${two(safe.inSeconds % 60)}';
  return localizedDigits(context, text);
}
