import 'package:equatable/equatable.dart';

// States of the live Quran radio.
sealed class QuranRadioState extends Equatable {
  // Creates the state.
  const QuranRadioState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The radio is off.
class QuranRadioInitial extends QuranRadioState {
  // Creates the state.
  const QuranRadioInitial();
}

// The radio is connecting to the broadcast.
class QuranRadioLoading extends QuranRadioState {
  // Creates the state.
  const QuranRadioLoading();
}

// The radio is connected; it may be playing or waiting for more of the stream.
class QuranRadioSuccess extends QuranRadioState {
  final bool isPlaying;
  final bool isBuffering;

  // Creates the state.
  const QuranRadioSuccess({required this.isPlaying, required this.isBuffering});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [isPlaying, isBuffering];
}

// The broadcast could not be reached.
class QuranRadioError extends QuranRadioState {
  final String message;

  // Creates the state with a translation key describing the problem.
  const QuranRadioError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
