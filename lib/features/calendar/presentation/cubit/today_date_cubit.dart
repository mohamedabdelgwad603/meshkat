import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/calendar/domain/repo/calendar_repo.dart';
import 'package:mishkat/features/calendar/presentation/cubit/today_date_state.dart';

// Keeps today's Gregorian and Hijri dates for the home card, refreshing after midnight.
class TodayDateCubit extends Cubit<TodayDateState> {
  final CalendarRepo _repo;
  Timer? _midnight;

  // Creates the cubit with the calendar repository.
  TodayDateCubit(this._repo) : super(const TodayDateInitial());

  // Returns the cubit provided above the given context.
  static TodayDateCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads today's dates and schedules the next refresh just after midnight.
  Future<void> load() async {
    if (isClosed) return;
    if (state is! TodayDateSuccess) emit(const TodayDateLoading());
    final result = await _repo.getToday();
    if (isClosed) return;
    result.fold(
      (failure) => emit(TodayDateError(failure.message)),
      (today) => emit(TodayDateSuccess(today)),
    );
    _scheduleMidnight();
  }

  // Sets a timer that reloads the dates a few seconds after the next midnight.
  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 5);
    _midnight = Timer(next.difference(now), load);
  }

  // Stops the midnight timer.
  @override
  Future<void> close() {
    _midnight?.cancel();
    return super.close();
  }
}
