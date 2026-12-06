import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/prayer_times/data/models/city_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_location_model.dart';
import 'package:mishkat/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:mishkat/features/prayer_times/data/requests_params/prayer_times_params.dart';
import 'package:mishkat/features/prayer_times/domain/repo/prayer_times_repo.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_state.dart';

// App-wide holder of today's prayer times, recalculated at midnight, on resume, on timezone change and on moving.
class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  final PrayerTimesRepo _repo;
  Timer? _midnightTimer;
  AppLifecycleListener? _lifecycle;
  bool _awaitingSettings = false;

  // Distance the device must move before the location is updated.
  static const double moveThresholdKm = 20;

  // Creates the cubit with the prayer-times repository.
  PrayerTimesCubit(this._repo) : super(const PrayerTimesInitial());

  // Returns the cubit provided above the given context.
  static PrayerTimesCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the saved location once and starts watching for resume; asks for a location when none is saved.
  Future<void> load() async {
    if (state is! PrayerTimesInitial) return;
    _lifecycle ??= AppLifecycleListener(onResume: _onResume);
    final location = _repo.getSavedLocation();
    if (isClosed) return;
    if (location == null) {
      emit(const PrayerTimesNeedsLocation());
      return;
    }
    _recalculate(location, _repo.getSettings());
    await refresh();
  }

  // Asks for the device location once, on the app's very first launch, when no place is saved yet.
  Future<void> askOnFirstLaunch() async {
    await load();
    if (isClosed || _repo.wasLocationAsked()) return;
    await _repo.markLocationAsked();
    if (state is! PrayerTimesNeedsLocation) return;
    await useDeviceLocation();
  }

  // Takes the next step towards a location: retries, turns location on, or opens the settings that block it.
  Future<void> enableLocation() async {
    final current = state;
    final message = current is PrayerTimesNeedsLocation ? current.message : null;
    if (message == TextManager.locationDenied) return openAppSettings();
    if (message == TextManager.locationServiceOff && !_repo.turnsOnLocationInApp) {
      _awaitingSettings = true;
      return _repo.openLocationSettings();
    }
    await useDeviceLocation();
  }

  // Uses the device position and returns the failure message key when it could not.
  Future<String?> useDeviceLocation() async {
    final previous = state;
    if (isClosed) return null;
    emit(const PrayerTimesLoading());
    final result = await _repo.locateDevice();
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(previous is PrayerTimesSuccess ? previous : PrayerTimesNeedsLocation(message: failure.message));
        return failure.message;
      },
      (location) {
        _recalculate(location, _repo.getSettings());
        return null;
      },
    );
  }

  // Uses a city picked by hand and returns the failure message key when it could not.
  Future<String?> selectCity(CityModel city) async {
    final result = await _repo.selectCity(city);
    if (isClosed) return null;
    return result.fold((failure) => failure.message, (location) {
      _recalculate(location, _repo.getSettings());
      return null;
    });
  }

  // Applies and saves new calculation settings.
  Future<void> updateSettings(PrayerSettingsModel settings) async {
    final current = state;
    if (current is! PrayerTimesSuccess) return;
    _recalculate(current.data.location, settings);
    await _repo.saveSettings(settings);
  }

  // Recalculates after a timezone change, a move of more than 20 km or a new day.
  Future<void> refresh() async {
    final current = state;
    if (current is! PrayerTimesSuccess) return;
    await _repo.syncTimezone();
    final moved = await _repo.refreshDeviceLocation(current.data.location, moveThresholdKm);
    if (isClosed) return;
    final latest = state;
    if (latest is! PrayerTimesSuccess) return;
    final location = moved.getOrElse(() => null) ?? latest.data.location;
    _recalculate(location, latest.data.settings);
  }

  // Opens the app's page in the system settings, for a denied location permission.
  Future<void> openAppSettings() {
    _awaitingSettings = true;
    return _repo.openAppSettings();
  }

  // Retries the location after returning from the system settings, otherwise refreshes the times.
  Future<void> _onResume() async {
    if (_awaitingSettings && state is PrayerTimesNeedsLocation) {
      _awaitingSettings = false;
      await useDeviceLocation();
      return;
    }
    await refresh();
  }

  // Calculates today and tomorrow at the place, emits them and arms the midnight timer.
  void _recalculate(PrayerLocationModel location, PrayerSettingsModel settings) {
    if (isClosed) return;
    final today = _repo.todayAt(location);
    final todayTimes = _repo.calculateDay(PrayerTimesParams(location: location, settings: settings, date: today));
    final tomorrowTimes = _repo.calculateDay(
      PrayerTimesParams(location: location, settings: settings, date: DateTime(today.year, today.month, today.day + 1)),
    );
    if (todayTimes.isLeft() || tomorrowTimes.isLeft()) {
      todayTimes.fold((failure) => emit(PrayerTimesError(failure.message)), (_) {});
      tomorrowTimes.fold((failure) => emit(PrayerTimesError(failure.message)), (_) {});
      return;
    }
    emit(PrayerTimesSuccess(PrayerTimesData(
      location: location,
      settings: settings,
      method: _repo.resolveMethod(location, settings),
      today: todayTimes.getOrElse(() => throw StateError('unreachable')),
      tomorrow: tomorrowTimes.getOrElse(() => throw StateError('unreachable')),
    )));
    _midnightTimer?.cancel();
    _midnightTimer = Timer(_repo.timeUntilNextDay(location) + const Duration(seconds: 5), refresh);
  }

  // Stops the midnight timer and the lifecycle listener.
  @override
  Future<void> close() {
    _midnightTimer?.cancel();
    _lifecycle?.dispose();
    return super.close();
  }
}
