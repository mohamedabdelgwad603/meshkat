// A city from the bundled GeoNames list, with its coordinates and timezone.
class CityModel {
  final int id;
  final String nameEn;
  final String nameAr;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String timezone;

  // Creates the city.
  const CityModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timezone,
  });

  // Parses a city from the bundled cities JSON.
  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
        id: json['id'] as int,
        nameEn: json['en'] as String,
        nameAr: json['ar'] as String? ?? json['en'] as String,
        countryCode: json['cc'] as String,
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lng'] as num).toDouble(),
        timezone: json['tz'] as String,
      );

  // Returns the city name suited to the current language.
  String displayName(bool isArabic) => isArabic ? nameAr : nameEn;

  // Builds a placeholder city for Skeletonizer loading states.
  factory CityModel.dummy() => const CityModel(
        id: 360630,
        nameEn: 'Cairo',
        nameAr: 'القاهرة',
        countryCode: 'EG',
        latitude: 30.0626,
        longitude: 31.2497,
        timezone: 'Africa/Cairo',
      );
}

// Every bundled city with the country names used to label them.
class CitiesDataModel {
  final List<CityModel> cities;
  final Map<String, (String en, String ar)> countries;

  // Creates the data.
  const CitiesDataModel({required this.cities, required this.countries});

  // Parses the bundled cities JSON.
  factory CitiesDataModel.fromJson(Map<String, dynamic> json) => CitiesDataModel(
        cities: [for (final c in json['cities'] as List<dynamic>) CityModel.fromJson(c as Map<String, dynamic>)],
        countries: {
          for (final e in (json['countries'] as Map<String, dynamic>).entries)
            e.key: (
              (e.value as Map<String, dynamic>)['en'] as String,
              (e.value as Map<String, dynamic>)['ar'] as String
            ),
        },
      );

  // Returns the country name suited to the current language.
  String countryName(String code, bool isArabic) {
    final names = countries[code];
    if (names == null) return code;
    return isArabic ? names.$2 : names.$1;
  }
}
