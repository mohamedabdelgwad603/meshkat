import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/quran_radio/data/requests_params/play_radio_params.dart';

// Contract for playing the live Quran radio.
abstract class QuranRadioRepo {
  // Starts the station's live stream.
  Future<Either<Failure, void>> play(PlayRadioParams params);

  // Stops the live stream.
  Future<Either<Failure, void>> stop();
}
