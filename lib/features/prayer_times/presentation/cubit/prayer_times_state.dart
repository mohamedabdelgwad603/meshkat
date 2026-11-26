import 'package:equatable/equatable.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_day_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_method.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:timezone/timezone.dart' as tz;

// Today's and tomorrow's prayer times with where and how they were calculated.
class PrayerTimesData extends Equatable {
  final PrayerLocationModel location;
  final PrayerSettingsModel settings;
  final PrayerMethod method;
  final PrayerDayModel today;
  final PrayerDayModel tomorrow;

  // Creates the data.
  const PrayerTimesData({
    required this.location,
    required this.settings,
    required this.method,
    required this.today,
    required this.tomorrow,
  });

  // Returns the next prayer after the given moment and its time, rolling over to tomorrow's Fajr after Isha.
  (DailyPrayer, tz.TZDateTime) nextPrayer(DateTime now) {
    final prayer = today.nextAfter(now);
    if (prayer != null) return (prayer, today.timeOf(prayer));
    return (DailyPrayer.fajr, tomorrow.fajr);
  }

  // Returns the next Fajr after the given moment: today's while it is still ahead, otherwise tomorrow's.
  tz.TZDateTime nextFajr(DateTime now) => today.fajr.isAfter(now) ? today.fajr : tomorrow.fajr;

  // Builds placeholder data for Skeletonizer loading states.
  factory PrayerTimesData.dummy() => PrayerTimesData(
        location: PrayerLocationModel.dummy(),
        settings: PrayerSettingsModel.dummy(),
        method: PrayerMethod.egyptian,
        today: PrayerDayModel.dummy(),
        tomorrow: PrayerDayModel.dummy(),
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [location, settings, method, today.date, today.fajr, today.isha];
}

// Base state of prayer times.
abstract class PrayerTimesState extends Equatable {
  // Creates the base state.
  const PrayerTimesState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Prayer times have not been requested yet.
class PrayerTimesInitial extends PrayerTimesState {
  // Creates the initial state.
  const PrayerTimesInitial();
}

// The location or the times are being worked out.
class PrayerTimesLoading extends PrayerTimesState {
  // Creates the loading state.
  const PrayerTimesLoading();
}

// No location is known yet; message is a translation key explaining why, when an attempt failed.
class PrayerTimesNeedsLocation extends PrayerTimesState {
  final String? message;

  // Creates the state.
  const PrayerTimesNeedsLocation({this.message});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}

// The prayer times are available.
class PrayerTimesSuccess extends PrayerTimesState {
  final PrayerTimesData data;

  // Creates the success state.
  const PrayerTimesSuccess(this.data);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [data];
}

// The times could not be calculated; message is a translation key.
class PrayerTimesError extends PrayerTimesState {
  final String message;

  // Creates the error state.
  const PrayerTimesError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
