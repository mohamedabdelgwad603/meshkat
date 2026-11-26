import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_message_state.dart';

// Picks one verse or hadith about Fajr for the morning message, a different one each day.
class FajrMessageCubit extends Cubit<FajrMessageState> {
  final FajrCampaignRepo _repo;

  // Creates the cubit with the campaign repository.
  FajrMessageCubit(this._repo) : super(const FajrMessageInitial());

  // Returns the cubit provided above the given context.
  static FajrMessageCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the messages and shows the one for today's date.
  Future<void> load() async {
    if (isClosed) return;
    emit(const FajrMessageLoading());
    final result = await _repo.getMessages();
    if (isClosed) return;
    final today = _repo.today();
    result.fold(
      (failure) => emit(FajrMessageError(failure.message)),
      (messages) {
        final index =
            DateTime.utc(today.year, today.month, today.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
        emit(FajrMessageSuccess(messages.messages[index % messages.messages.length]));
      },
    );
  }
}
