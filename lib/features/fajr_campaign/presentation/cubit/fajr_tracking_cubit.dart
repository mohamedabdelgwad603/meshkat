import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_state.dart';

// App-wide holder of the prayed days, the streak and the 40-day challenge.
class FajrTrackingCubit extends Cubit<FajrTrackingState> {
  final FajrCampaignRepo _repo;

  // Creates the cubit with the campaign repository.
  FajrTrackingCubit(this._repo) : super(const FajrTrackingInitial());

  // Returns the cubit provided above the given context.
  static FajrTrackingCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the prayed days against today's date.
  void load() {
    if (isClosed) return;
    emit(FajrTrackingSuccess(FajrTrackingData(tracking: _repo.getTracking(), today: _repo.today())));
  }

  // Marks or unmarks today and returns true when today became marked.
  Future<bool> setToday(bool prayed) => _setPrayed(_repo.today(), prayed);

  // Marks or unmarks yesterday, for a day the user forgot to mark.
  Future<bool> setYesterday(bool prayed) {
    final today = _repo.today();
    return _setPrayed(DateTime(today.year, today.month, today.day - 1), prayed);
  }

  // Starts the 40-day challenge today.
  Future<void> startChallenge() async => _apply(await _repo.startChallenge(_repo.today()));

  // Saves one day and returns true when it became marked.
  Future<bool> _setPrayed(DateTime date, bool prayed) async {
    _apply(await _repo.setPrayed(date, prayed));
    return prayed && state is FajrTrackingSuccess;
  }

  // Emits the saved tracking, or an error when it could not be saved.
  void _apply(Either<Failure, FajrTrackingModel> result) {
    if (isClosed) return;
    result.fold(
      (failure) => emit(FajrTrackingError(failure.message)),
      (tracking) => emit(FajrTrackingSuccess(FajrTrackingData(tracking: tracking, today: _repo.today()))),
    );
  }
}
