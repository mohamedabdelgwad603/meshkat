import 'package:equatable/equatable.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_method.dart';

// Asr juristic conventions.
enum AsrMadhab { shafii, hanafi }

// High-latitude rules; auto picks the seventh of the night above 48° and the middle of the night below.
enum HighLatitudeOption { auto, middleOfTheNight, seventhOfTheNight, twilightAngle }

// The five daily prayers, in order.
enum DailyPrayer { fajr, dhuhr, asr, maghrib, isha }

// The user's calculation choices; a null method means "pick from the country".
class PrayerSettingsModel extends Equatable {
  final PrayerMethod? method;
  final AsrMadhab madhab;
  final HighLatitudeOption highLatitude;
  final Map<DailyPrayer, int> adjustments;

  static const int maxAdjustment = 10;

  // Creates the settings.
  const PrayerSettingsModel({
    this.method,
    this.madhab = AsrMadhab.shafii,
    this.highLatitude = HighLatitudeOption.auto,
    this.adjustments = const {},
  });

  // Parses the settings from the local cache, ignoring unknown values.
  factory PrayerSettingsModel.fromJson(Map<String, dynamic> json) {
    final rawAdjustments = json['adjustments'] as Map<String, dynamic>? ?? const {};
    return PrayerSettingsModel(
      method: PrayerMethod.byName(json['method'] as String?),
      madhab: AsrMadhab.values.firstWhere((m) => m.name == json['madhab'], orElse: () => AsrMadhab.shafii),
      highLatitude: HighLatitudeOption.values.firstWhere(
        (h) => h.name == json['highLatitude'],
        orElse: () => HighLatitudeOption.auto,
      ),
      adjustments: {
        for (final prayer in DailyPrayer.values)
          if (rawAdjustments[prayer.name] is int)
            prayer: (rawAdjustments[prayer.name] as int).clamp(-maxAdjustment, maxAdjustment).toInt(),
      },
    );
  }

  // Serializes the settings for the local cache.
  Map<String, dynamic> toJson() => {
        'method': method?.name,
        'madhab': madhab.name,
        'highLatitude': highLatitude.name,
        'adjustments': {for (final e in adjustments.entries) e.key.name: e.value},
      };

  // Returns the minutes added to the given prayer.
  int adjustmentOf(DailyPrayer prayer) => adjustments[prayer] ?? 0;

  // Returns a copy with the given fields replaced; pass clearMethod to go back to the country default.
  PrayerSettingsModel copyWith({
    PrayerMethod? method,
    bool clearMethod = false,
    AsrMadhab? madhab,
    HighLatitudeOption? highLatitude,
    Map<DailyPrayer, int>? adjustments,
  }) =>
      PrayerSettingsModel(
        method: clearMethod ? null : (method ?? this.method),
        madhab: madhab ?? this.madhab,
        highLatitude: highLatitude ?? this.highLatitude,
        adjustments: adjustments ?? this.adjustments,
      );

  // Builds default settings for Skeletonizer loading states.
  factory PrayerSettingsModel.dummy() => const PrayerSettingsModel();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [method, madhab, highLatitude, adjustments];
}
