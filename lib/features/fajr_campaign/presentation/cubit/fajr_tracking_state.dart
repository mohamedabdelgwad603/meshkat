import 'package:equatable/equatable.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';

// The prayed days with the date they are measured against.
class FajrTrackingData extends Equatable {
  final FajrTrackingModel tracking;
  final DateTime today;

  // Creates the data.
  const FajrTrackingData({required this.tracking, required this.today});

  // Returns yesterday's date.
  DateTime get yesterday => DateTime(today.year, today.month, today.day - 1);

  // Builds empty data for Skeletonizer loading states.
  factory FajrTrackingData.dummy() => FajrTrackingData(tracking: FajrTrackingModel.dummy(), today: DateTime(2026));

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [tracking, today];
}

// Base state of the Fajr tracking.
abstract class FajrTrackingState extends Equatable {
  // Creates the base state.
  const FajrTrackingState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Tracking has not loaded yet.
class FajrTrackingInitial extends FajrTrackingState {
  // Creates the initial state.
  const FajrTrackingInitial();
}

// Tracking is loading.
class FajrTrackingLoading extends FajrTrackingState {
  // Creates the loading state.
  const FajrTrackingLoading();
}

// Tracking is available.
class FajrTrackingSuccess extends FajrTrackingState {
  final FajrTrackingData data;

  // Creates the success state.
  const FajrTrackingSuccess(this.data);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [data];
}

// Tracking could not be saved; message is a translation key.
class FajrTrackingError extends FajrTrackingState {
  final String message;

  // Creates the error state.
  const FajrTrackingError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
