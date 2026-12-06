import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/calendar/data/requests_params/ramadan_reminders_params.dart';
import 'package:mishkat/features/calendar/domain/repo/calendar_repo.dart';
import 'package:mishkat/features/calendar/presentation/cubit/ramadan_countdown_state.dart';

// Keeps the days left until Ramadan for the home card, counting down after each midnight.
class RamadanCountdownCubit extends Cubit<RamadanCountdownState> {
  final CalendarRepo _repo;
  Timer? _midnight;

  // Creates the cubit with the calendar repository.
  RamadanCountdownCubit(this._repo) : super(const RamadanCountdownInitial());

  // Returns the cubit provided above the given context.
  static RamadanCountdownCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the countdown and schedules the next update just after midnight.
  Future<void> load() async {
    if (isClosed) return;
    if (state is! RamadanCountdownSuccess) emit(const RamadanCountdownLoading());
    final result = await _repo.getRamadanCountdown();
    if (isClosed) return;
    result.fold(
      (failure) => emit(RamadanCountdownError(failure.message)),
      (countdown) => emit(RamadanCountdownSuccess(countdown)),
    );
    _scheduleMidnight();
  }

  // Schedules the daily countdown notifications with the given translated texts, without changing what the card shows.
  Future<void> scheduleReminders(RamadanRemindersParams params) async {
    await _repo.scheduleRamadanReminders(params);
  }

  // Sets a timer that reloads the countdown a few seconds after the next midnight.
  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    _midnight = Timer(DateTime(now.year, now.month, now.day + 1, 0, 0, 5).difference(now), load);
  }

  // Stops the midnight timer.
  @override
  Future<void> close() {
    _midnight?.cancel();
    return super.close();
  }
}
