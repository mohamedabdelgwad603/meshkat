import 'package:equatable/equatable.dart';
import 'package:mishkat/features/prayer_times/data/datasources/cities_local_data_source.dart';

// Where prayer times are calculated: device position or a city picked by hand.
class PrayerLocationModel extends Equatable {
  final double latitude;
  final double longitude;
  final String countryCode;
  final String nameEn;
  final String nameAr;
  final String? timezone;

  // Creates the location; a null timezone means the device's own timezone.
  const PrayerLocationModel({
    required this.latitude,
    required this.longitude,
    required this.countryCode,
    required this.nameEn,
    required this.nameAr,
    this.timezone,
  });

  // Tells whether the user picked a city instead of sharing the device position.
  bool get isManual => timezone != null;

  // Parses the location from the local cache.
  factory PrayerLocationModel.fromJson(Map<String, dynamic> json) => PrayerLocationModel(
        latitude: (json['lat'] as num).toDouble(),
        longitude: (json['lng'] as num).toDouble(),
        countryCode: json['cc'] as String? ?? '',
        nameEn: json['en'] as String? ?? '',
        nameAr: json['ar'] as String? ?? '',
        timezone: json['tz'] as String?,
      );

  // Serializes the location for the local cache.
  Map<String, dynamic> toJson() => {
        'lat': latitude,
        'lng': longitude,
        'cc': countryCode,
        'en': nameEn,
        'ar': nameAr,
        'tz': timezone,
      };

  // Returns the place name suited to the current language.
  String displayName(bool isArabic) => isArabic ? nameAr : nameEn;

  // Returns the great-circle distance to another point in kilometres.
  double distanceKmTo(double lat, double lng) => haversineKm(latitude, longitude, lat, lng);

  // Builds a placeholder location for Skeletonizer loading states.
  factory PrayerLocationModel.dummy() => const PrayerLocationModel(
        latitude: 30.0444,
        longitude: 31.2357,
        countryCode: 'EG',
        nameEn: 'Cairo',
        nameAr: 'القاهرة',
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [latitude, longitude, countryCode, timezone];
}
