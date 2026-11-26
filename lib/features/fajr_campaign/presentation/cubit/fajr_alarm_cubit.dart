import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/fajr_campaign/data/models/alarm_payload_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_message_model.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_alarm_state.dart';

// Shows the alarm screen over the lock screen and silences the alarm once the user holds the button.
class FajrAlarmCubit extends Cubit<FajrAlarmState> {
  final FajrCampaignRepo _repo;
  AlarmPayloadModel? _alarm;

  // Creates the cubit with the campaign repository.
  FajrAlarmCubit(this._repo) : super(const FajrAlarmInitial());

  // Returns the cubit provided above the given context.
  static FajrAlarmCubit get(BuildContext context) => BlocProvider.of(context);

  // Shows the screen over the lock screen and loads the verse.
  Future<void> open(String? payload) async {
    _alarm = AlarmPayloadModel.decode(payload);
    await _repo.showOverLockScreen(true);
    if (isClosed) return;
    emit(const FajrAlarmLoading());
    final result = await _repo.getMessages();
    if (isClosed) return;
    result.fold(
      (failure) => emit(FajrAlarmSuccess(verse: FajrMessageModel.dummy())),
      (messages) => emit(FajrAlarmSuccess(verse: messages.dismissVerse)),
    );
  }

  // Silences the alarm and stops showing over the lock screen.
  Future<void> dismiss() async {
    final alarm = _alarm;
    if (alarm != null) await _repo.stopAlarm(alarm.id);
    await _repo.showOverLockScreen(false);
    final current = state;
    if (isClosed) return;
    if (current is FajrAlarmSuccess) emit(FajrAlarmSuccess(verse: current.verse, dismissed: true));
  }

  // Makes sure the lock-screen flags are cleared when the screen goes away.
  @override
  Future<void> close() async {
    await _repo.showOverLockScreen(false);
    return super.close();
  }
}
