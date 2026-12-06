import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/quran_radio/data/models/quran_radio_station_model.dart';
import 'package:mishkat/features/quran_radio/data/requests_params/play_radio_params.dart';
import 'package:mishkat/features/quran_radio/domain/repo/quran_radio_repo.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_state.dart';

// Drives the live Quran radio on the shared player: starting, stopping and following its playback.
class QuranRadioCubit extends Cubit<QuranRadioState> {
  final QuranRadioRepo _repo;
  final AudioPlayerService _audio;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  // Creates the cubit and follows the shared player while it plays the radio.
  QuranRadioCubit(this._repo, this._audio) : super(const QuranRadioInitial()) {
    _subscriptions
      ..add(_audio.statusStream.listen((s) {
        if (isClosed || _audio.owner != AudioOwner.radio || state is QuranRadioInitial) return;
        if (state is QuranRadioError) return;
        emit(QuranRadioSuccess(isPlaying: s.isPlaying, isBuffering: s.isBuffering));
      }))
      ..add(_audio.errorStream.listen((_) {
        if (isClosed || _audio.owner != AudioOwner.radio || state is QuranRadioInitial) return;
        emit(const QuranRadioError(TextManager.radioUnavailable));
      }))
      ..add(_audio.ownerStream.listen((owner) {
        if (isClosed || owner == AudioOwner.radio) return;
        emit(const QuranRadioInitial());
      }));
  }

  // Returns the cubit provided above the given context.
  static QuranRadioCubit get(BuildContext context) => BlocProvider.of(context);

  // Tells whether the radio is on, connecting or playing.
  bool get isOn => state is QuranRadioLoading || state is QuranRadioSuccess;

  // Starts the radio when it is off and stops it when it is on.
  Future<void> toggle({required String title, required String artist}) =>
      isOn ? stop() : play(title: title, artist: artist);

  // Connects to the live broadcast and starts it.
  Future<void> play({required String title, required String artist}) async {
    if (isClosed) return;
    emit(const QuranRadioLoading());
    final result =
        await _repo.play(PlayRadioParams(station: QuranRadioStationModel.cairo, title: title, artist: artist));
    if (isClosed) return;
    result.fold(
      (_) => emit(const QuranRadioError(TextManager.radioUnavailable)),
      (_) {
        if (state is QuranRadioLoading) emit(const QuranRadioSuccess(isPlaying: true, isBuffering: true));
      },
    );
  }

  // Stops the broadcast.
  Future<void> stop() async {
    if (isClosed) return;
    emit(const QuranRadioInitial());
    if (_audio.owner == AudioOwner.radio) await _repo.stop();
  }

  // Stops following the player; the broadcast itself keeps playing in the background.
  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
