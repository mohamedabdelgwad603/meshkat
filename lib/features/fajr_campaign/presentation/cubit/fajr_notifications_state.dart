import 'package:equatable/equatable.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_status_model.dart';

// The campaign's notification settings and what the platform currently allows.
class FajrNotificationsData extends Equatable {
  final FajrSettingsModel settings;
  final FajrStatusModel status;
  final bool alarmKitDenied;
  final bool notificationsAsked;

  // Creates the data; notificationsAsked turns true once the system prompt was shown in this run.
  const FajrNotificationsData({
    required this.settings,
    required this.status,
    this.alarmKitDenied = false,
    this.notificationsAsked = false,
  });

  // Tells whether the alarm is switched on but cannot ring yet because something is missing.
  bool get alarmBlocked =>
      settings.masterEnabled &&
      settings.alarmEnabled &&
      (!status.hasLocation || !status.notificationsEnabled && !status.alarmKitAvailable);

  // Returns a copy with the given fields replaced.
  FajrNotificationsData copyWith({
    FajrSettingsModel? settings,
    FajrStatusModel? status,
    bool? alarmKitDenied,
    bool? notificationsAsked,
  }) =>
      FajrNotificationsData(
        settings: settings ?? this.settings,
        status: status ?? this.status,
        alarmKitDenied: alarmKitDenied ?? this.alarmKitDenied,
        notificationsAsked: notificationsAsked ?? this.notificationsAsked,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [settings, status, alarmKitDenied, notificationsAsked];
}

// Base state of the campaign notifications.
abstract class FajrNotificationsState extends Equatable {
  // Creates the base state.
  const FajrNotificationsState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The settings have not loaded yet.
class FajrNotificationsInitial extends FajrNotificationsState {
  // Creates the initial state.
  const FajrNotificationsInitial();
}

// The settings are loading.
class FajrNotificationsLoading extends FajrNotificationsState {
  // Creates the loading state.
  const FajrNotificationsLoading();
}

// The settings and status are available.
class FajrNotificationsSuccess extends FajrNotificationsState {
  final FajrNotificationsData data;

  // Creates the success state.
  const FajrNotificationsSuccess(this.data);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [data];
}

// The settings could not be loaded or applied; message is a translation key.
class FajrNotificationsError extends FajrNotificationsState {
  final String message;

  // Creates the error state.
  const FajrNotificationsError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
