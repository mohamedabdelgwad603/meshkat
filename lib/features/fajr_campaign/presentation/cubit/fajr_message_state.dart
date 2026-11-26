import 'package:equatable/equatable.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_message_model.dart';

// Base state of the morning message.
abstract class FajrMessageState extends Equatable {
  // Creates the base state.
  const FajrMessageState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The message has not loaded yet.
class FajrMessageInitial extends FajrMessageState {
  // Creates the initial state.
  const FajrMessageInitial();
}

// The message is loading.
class FajrMessageLoading extends FajrMessageState {
  // Creates the loading state.
  const FajrMessageLoading();
}

// A verse or hadith picked for this morning.
class FajrMessageSuccess extends FajrMessageState {
  final FajrMessageModel message;

  // Creates the success state.
  const FajrMessageSuccess(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message.text];
}

// The messages could not be loaded; message is a translation key.
class FajrMessageError extends FajrMessageState {
  final String message;

  // Creates the error state.
  const FajrMessageError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
