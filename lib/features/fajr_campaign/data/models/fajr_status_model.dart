import 'package:equatable/equatable.dart';

// What the platform currently allows for the Fajr campaign, used for the warning banners.
class FajrStatusModel extends Equatable {
  final bool notificationsEnabled;
  final bool exactAlarmsAllowed;
  final bool alarmKitAvailable;
  final bool hasLocation;
  final bool isIos;

  // Creates the status.
  const FajrStatusModel({
    required this.notificationsEnabled,
    required this.exactAlarmsAllowed,
    required this.alarmKitAvailable,
    required this.hasLocation,
    required this.isIos,
  });

  // Builds an all-clear status for Skeletonizer loading states.
  factory FajrStatusModel.dummy() => const FajrStatusModel(
        notificationsEnabled: true,
        exactAlarmsAllowed: true,
        alarmKitAvailable: false,
        hasLocation: true,
        isIos: false,
      );

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [notificationsEnabled, exactAlarmsAllowed, alarmKitAvailable, hasLocation, isIos];
}
