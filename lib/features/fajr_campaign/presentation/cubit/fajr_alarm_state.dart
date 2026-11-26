import 'package:equatable/equatable.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_message_model.dart';

// Base state of the alarm screen.
abstract class FajrAlarmState extends Equatable {
  // Creates the base state.
  const FajrAlarmState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The verse has not loaded yet.
class FajrAlarmInitial extends FajrAlarmState {
  // Creates the initial state.
  const FajrAlarmInitial();
}

// The verse is loading.
class FajrAlarmLoading extends FajrAlarmState {
  // Creates the loading state.
  const FajrAlarmLoading();
}

// The alarm screen is showing its verse; dismissed turns true once the user held the button.
class FajrAlarmSuccess extends FajrAlarmState {
  final FajrMessageModel verse;
  final bool dismissed;

  // Creates the success state.
  const FajrAlarmSuccess({required this.verse, this.dismissed = false});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [verse.text, dismissed];
}

// The verse could not be loaded; message is a translation key.
class FajrAlarmError extends FajrAlarmState {
  final String message;

  // Creates the error state.
  const FajrAlarmError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
