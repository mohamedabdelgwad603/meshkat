import 'package:equatable/equatable.dart';
import 'package:mishkat/features/fajr_campaign/data/models/prayer_moment.dart';

// Bundled alarm tones; the value is the file name without extension on both platforms.
enum AlarmSound {
  gentle('fajr_gentle'),
  classic('fajr_classic');

  final String fileName;

  // Creates the tone with its file name.
  const AlarmSound(this.fileName);
}

// When the bedtime reminder fires.
enum BedtimeMode { afterIsha, fixedTime }

// Every Fajr-campaign notification switch and option, all stored on the device.
class FajrSettingsModel extends Equatable {
  final bool masterEnabled;
  final bool alarmEnabled;
  final int alarmMinutesBefore;
  final AlarmSound sound;
  final bool vibrate;
  final bool snoozeEnabled;
  final int autoStopMinutes;
  final bool bedtimeEnabled;
  final BedtimeMode bedtimeMode;
  final int bedtimeOffsetMinutes;
  final int bedtimeHour;
  final int bedtimeMinute;
  final Set<PrayerMoment> prayerNotifications;
  final int prayerLeadMinutes;

  static const List<int> minutesBeforeOptions = [0, 5, 10, 15, 20, 30, 45, 60];
  static const List<int> autoStopOptions = [5, 10, 15];
  static const List<int> bedtimeOffsetOptions = [60, 90, 120, 150, 180];
  static const List<int> prayerLeadOptions = [0, 5, 10, 15];

  // Creates the settings; the alarm, bedtime reminder and prayer notifications start off, prayer notifications come at the time itself.
  const FajrSettingsModel({
    this.masterEnabled = true,
    this.alarmEnabled = false,
    this.alarmMinutesBefore = 0,
    this.sound = AlarmSound.gentle,
    this.vibrate = true,
    this.snoozeEnabled = true,
    this.autoStopMinutes = 10,
    this.bedtimeEnabled = false,
    this.bedtimeMode = BedtimeMode.afterIsha,
    this.bedtimeOffsetMinutes = 120,
    this.bedtimeHour = 22,
    this.bedtimeMinute = 0,
    this.prayerNotifications = const {},
    this.prayerLeadMinutes = 0,
  });

  // Tells whether any notification type is switched on.
  bool get anyEnabled => (masterEnabled && (alarmEnabled || bedtimeEnabled)) || prayerNotifications.isNotEmpty;

  // Parses the settings from the local cache, clamping out-of-range values.
  factory FajrSettingsModel.fromJson(Map<String, dynamic> json) {
    const d = FajrSettingsModel();
    int pick(String key, List<int> options, int fallback) {
      final value = json[key];
      return value is int && options.contains(value) ? value : fallback;
    }

    return FajrSettingsModel(
      masterEnabled: json['master'] as bool? ?? d.masterEnabled,
      alarmEnabled: json['alarm'] as bool? ?? d.alarmEnabled,
      alarmMinutesBefore: pick('before', minutesBeforeOptions, d.alarmMinutesBefore),
      sound: AlarmSound.values.firstWhere((s) => s.name == json['sound'], orElse: () => d.sound),
      vibrate: json['vibrate'] as bool? ?? d.vibrate,
      snoozeEnabled: json['snooze'] as bool? ?? d.snoozeEnabled,
      autoStopMinutes: pick('autoStop', autoStopOptions, d.autoStopMinutes),
      bedtimeEnabled: json['bedtime'] as bool? ?? d.bedtimeEnabled,
      bedtimeMode: BedtimeMode.values.firstWhere((m) => m.name == json['bedtimeMode'], orElse: () => d.bedtimeMode),
      bedtimeOffsetMinutes: pick('bedtimeOffset', bedtimeOffsetOptions, d.bedtimeOffsetMinutes),
      bedtimeHour: ((json['bedtimeHour'] as int?) ?? d.bedtimeHour).clamp(0, 23).toInt(),
      bedtimeMinute: ((json['bedtimeMinute'] as int?) ?? d.bedtimeMinute).clamp(0, 59).toInt(),
      prayerNotifications: _moments(json['prayers']),
      prayerLeadMinutes: pick('prayerLead', prayerLeadOptions, d.prayerLeadMinutes),
    );
  }

  // Reads a stored list of moment names, ignoring unknown ones.
  static Set<PrayerMoment> _moments(Object? names) {
    return {
      for (final name in (names as List<dynamic>? ?? const [])) ...PrayerMoment.values.where((p) => p.name == name),
    };
  }

  // Serializes the settings for the local cache.
  Map<String, dynamic> toJson() => {
        'master': masterEnabled,
        'alarm': alarmEnabled,
        'before': alarmMinutesBefore,
        'sound': sound.name,
        'vibrate': vibrate,
        'snooze': snoozeEnabled,
        'autoStop': autoStopMinutes,
        'bedtime': bedtimeEnabled,
        'bedtimeMode': bedtimeMode.name,
        'bedtimeOffset': bedtimeOffsetMinutes,
        'bedtimeHour': bedtimeHour,
        'bedtimeMinute': bedtimeMinute,
        'prayers': [for (final p in prayerNotifications) p.name],
        'prayerLead': prayerLeadMinutes,
      };

  // Returns a copy with the given fields replaced.
  FajrSettingsModel copyWith({
    bool? masterEnabled,
    bool? alarmEnabled,
    int? alarmMinutesBefore,
    AlarmSound? sound,
    bool? vibrate,
    bool? snoozeEnabled,
    int? autoStopMinutes,
    bool? bedtimeEnabled,
    BedtimeMode? bedtimeMode,
    int? bedtimeOffsetMinutes,
    int? bedtimeHour,
    int? bedtimeMinute,
    Set<PrayerMoment>? prayerNotifications,
    int? prayerLeadMinutes,
  }) =>
      FajrSettingsModel(
        masterEnabled: masterEnabled ?? this.masterEnabled,
        alarmEnabled: alarmEnabled ?? this.alarmEnabled,
        alarmMinutesBefore: alarmMinutesBefore ?? this.alarmMinutesBefore,
        sound: sound ?? this.sound,
        vibrate: vibrate ?? this.vibrate,
        snoozeEnabled: snoozeEnabled ?? this.snoozeEnabled,
        autoStopMinutes: autoStopMinutes ?? this.autoStopMinutes,
        bedtimeEnabled: bedtimeEnabled ?? this.bedtimeEnabled,
        bedtimeMode: bedtimeMode ?? this.bedtimeMode,
        bedtimeOffsetMinutes: bedtimeOffsetMinutes ?? this.bedtimeOffsetMinutes,
        bedtimeHour: bedtimeHour ?? this.bedtimeHour,
        bedtimeMinute: bedtimeMinute ?? this.bedtimeMinute,
        prayerNotifications: prayerNotifications ?? this.prayerNotifications,
        prayerLeadMinutes: prayerLeadMinutes ?? this.prayerLeadMinutes,
      );

  // Builds default settings for Skeletonizer loading states.
  factory FajrSettingsModel.dummy() => const FajrSettingsModel();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [
        masterEnabled,
        alarmEnabled,
        alarmMinutesBefore,
        sound,
        vibrate,
        snoozeEnabled,
        autoStopMinutes,
        bedtimeEnabled,
        bedtimeMode,
        bedtimeOffsetMinutes,
        bedtimeHour,
        bedtimeMinute,
        prayerNotifications,
        prayerLeadMinutes,
      ];
}
