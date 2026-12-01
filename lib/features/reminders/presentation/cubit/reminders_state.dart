import 'package:equatable/equatable.dart';

// Base state of the daily reminders and the app-notifications switch.
abstract class RemindersState extends Equatable {
  // Creates the base state.
  const RemindersState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Nothing has been loaded or scheduled yet.
class RemindersInitial extends RemindersState {
  // Creates the initial state.
  const RemindersInitial();
}

// Reminders are being scheduled or the switch is being changed.
class RemindersLoading extends RemindersState {
  // Creates the loading state.
  const RemindersLoading();
}

// The switch value is known; blocked means the device itself does not allow the app's notifications.
class RemindersSuccess extends RemindersState {
  final bool enabled;
  final bool blocked;

  // Creates the success state.
  const RemindersSuccess({required this.enabled, this.blocked = false});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [enabled, blocked];
}

// Scheduling failed; message is a translation key.
class RemindersError extends RemindersState {
  final String message;

  // Creates the error state.
  const RemindersError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
