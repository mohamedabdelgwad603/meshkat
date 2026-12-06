import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/quran_radio/data/datasources/quran_radio_data_source.dart';
import 'package:mishkat/features/quran_radio/data/requests_params/play_radio_params.dart';
import 'package:mishkat/features/quran_radio/domain/repo/quran_radio_repo.dart';

// Implementation of QuranRadioRepo over the radio data source.
class QuranRadioRepoImp implements QuranRadioRepo {
  final QuranRadioDataSource _dataSource;

  // Creates the repository with its data source.
  QuranRadioRepoImp(this._dataSource);

  // Starts the station's live stream.
  @override
  Future<Either<Failure, void>> play(PlayRadioParams params) => safeExecute(request: () => _dataSource.play(params));

  // Stops the live stream.
  @override
  Future<Either<Failure, void>> stop() => safeExecute(request: _dataSource.stop);
}
