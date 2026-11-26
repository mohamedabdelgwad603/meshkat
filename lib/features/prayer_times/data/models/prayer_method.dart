import 'package:adhan/adhan.dart';

// Prayer-time calculation conventions offered to the user, each mapped to adhan parameters.
enum PrayerMethod {
  muslimWorldLeague,
  egyptian,
  karachi,
  ummAlQura,
  dubai,
  northAmerica,
  kuwait,
  qatar,
  singapore,
  turkey,
  tehran,
  morocco;

  // Countries whose official convention differs from the Muslim World League default.
  static const Map<String, PrayerMethod> _byCountry = {
    'EG': PrayerMethod.egyptian,
    'SA': PrayerMethod.ummAlQura,
    'AE': PrayerMethod.dubai,
    'QA': PrayerMethod.qatar,
    'KW': PrayerMethod.kuwait,
    'TR': PrayerMethod.turkey,
    'PK': PrayerMethod.karachi,
    'IN': PrayerMethod.karachi,
    'BD': PrayerMethod.karachi,
    'US': PrayerMethod.northAmerica,
    'CA': PrayerMethod.northAmerica,
    'MA': PrayerMethod.morocco,
    'SG': PrayerMethod.singapore,
    'MY': PrayerMethod.singapore,
    'ID': PrayerMethod.singapore,
    'IR': PrayerMethod.tehran,
  };

  // Returns the convention used in the given ISO country code, or the Muslim World League one.
  static PrayerMethod forCountry(String? countryCode) =>
      _byCountry[countryCode?.toUpperCase()] ?? PrayerMethod.muslimWorldLeague;

  // Finds a method by its stored name, or returns null for an unknown name.
  static PrayerMethod? byName(String? name) {
    for (final method in values) {
      if (method.name == name) return method;
    }
    return null;
  }

  // Returns fresh adhan parameters for this convention.
  CalculationParameters parameters() {
    switch (this) {
      case PrayerMethod.muslimWorldLeague:
        return CalculationMethod.muslim_world_league.getParameters();
      case PrayerMethod.egyptian:
        return CalculationMethod.egyptian.getParameters();
      case PrayerMethod.karachi:
        return CalculationMethod.karachi.getParameters();
      case PrayerMethod.ummAlQura:
        return CalculationMethod.umm_al_qura.getParameters();
      case PrayerMethod.dubai:
        return CalculationMethod.dubai.getParameters();
      case PrayerMethod.northAmerica:
        return CalculationMethod.north_america.getParameters();
      case PrayerMethod.kuwait:
        return CalculationMethod.kuwait.getParameters();
      case PrayerMethod.qatar:
        return CalculationMethod.qatar.getParameters();
      case PrayerMethod.singapore:
        return CalculationMethod.singapore.getParameters();
      case PrayerMethod.turkey:
        return CalculationMethod.turkey.getParameters();
      case PrayerMethod.tehran:
        return CalculationMethod.tehran.getParameters();
      case PrayerMethod.morocco:
        // The Moroccan Ministry of Habous uses Fajr at 19° and Isha at 17°.
        return CalculationParameters(fajrAngle: 19, ishaAngle: 17, method: CalculationMethod.other);
    }
  }
}
