import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/calendar/data/models/hijri_date_model.dart';

// Fixed Hijri dates marked on the calendar.
enum IslamicOccasion {
  hijriNewYear(1, 1, TextManager.occasionHijriNewYear),
  ashura(1, 10, TextManager.occasionAshura),
  ramadanStart(9, 1, TextManager.occasionRamadanStart),
  eidAlFitr(10, 1, TextManager.occasionEidAlFitr),
  arafah(12, 9, TextManager.occasionArafah),
  eidAlAdha(12, 10, TextManager.occasionEidAlAdha);

  final int month;
  final int day;
  final String nameKey;

  // Creates an occasion on the given Hijri month and day.
  const IslamicOccasion(this.month, this.day, this.nameKey);

  // Returns the occasion that falls on the given Hijri date, if any.
  static IslamicOccasion? on(HijriDateModel date) {
    for (final o in values) {
      if (o.month == date.month && o.day == date.day) return o;
    }
    return null;
  }
}
