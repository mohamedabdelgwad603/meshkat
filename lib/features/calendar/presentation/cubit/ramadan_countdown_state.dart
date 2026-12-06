import 'package:equatable/equatable.dart';
import 'package:mishkat/features/calendar/data/models/ramadan_countdown_model.dart';

// Base state of the Ramadan countdown card.
abstract class RamadanCountdownState extends Equatable {
  // Creates the base state.
  const RamadanCountdownState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The countdown has not loaded yet.
class RamadanCountdownInitial extends RamadanCountdownState {
  // Creates the initial state.
  const RamadanCountdownInitial();
}

// The countdown is loading.
class RamadanCountdownLoading extends RamadanCountdownState {
  // Creates the loading state.
  const RamadanCountdownLoading();
}

// The countdown is ready.
class RamadanCountdownSuccess extends RamadanCountdownState {
  final RamadanCountdownModel countdown;

  // Creates the success state.
  const RamadanCountdownSuccess(this.countdown);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [countdown];
}

// The countdown failed to load; message is a translation key.
class RamadanCountdownError extends RamadanCountdownState {
  final String message;

  // Creates the error state.
  const RamadanCountdownError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
