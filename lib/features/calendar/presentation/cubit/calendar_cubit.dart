import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/calendar/data/requests_params/calendar_month_params.dart';
import 'package:mishkat/features/calendar/data/requests_params/hijri_offset_params.dart';
import 'package:mishkat/features/calendar/domain/repo/calendar_repo.dart';
import 'package:mishkat/features/calendar/presentation/cubit/calendar_state.dart';

// Drives the calendar screen: which calendar and month are shown, and the Hijri adjustment.
class CalendarCubit extends Cubit<CalendarState> {
  final CalendarRepo _repo;
  CalendarMode _mode = CalendarMode.hijri;
  int _year = 0;
  int _month = 0;
  int _weekStart = DateTime.saturday;

  // Creates the cubit with the calendar repository.
  CalendarCubit(this._repo) : super(const CalendarInitial());

  // Returns the cubit provided above the given context.
  static CalendarCubit get(BuildContext context) => BlocProvider.of(context);

  // The calendar the grid follows.
  CalendarMode get mode => _mode;

  // Opens on today's month in the Hijri calendar, with weeks starting on the given weekday.
  Future<void> init({required int weekStart}) async {
    _weekStart = weekStart;
    if (isClosed) return;
    emit(const CalendarLoading());
    final today = await _repo.getToday();
    if (isClosed) return;
    today.fold((failure) => emit(CalendarError(failure.message)), (day) {
      _year = day.hijri.year;
      _month = day.hijri.month;
    });
    if (today.isRight()) await _load();
  }

  // Moves the grid one month back or forward.
  Future<void> moveMonth(int delta) async {
    final shifted = DateTime(_year, _month + delta);
    _year = shifted.year;
    _month = shifted.month;
    await _load();
  }

  // Switches the grid to the other calendar, on today's month when it is shown, otherwise on the shown month's first day.
  Future<void> switchMode(CalendarMode mode) async {
    final current = state;
    if (mode == _mode || current is! CalendarSuccess) return;
    final days = current.month.days;
    final showsToday = days.any((d) => d.isToday);
    final anchor = showsToday ? current.today : days.first;
    _mode = mode;
    _year = mode == CalendarMode.hijri ? anchor.hijri.year : anchor.gregorian.year;
    _month = mode == CalendarMode.hijri ? anchor.hijri.month : anchor.gregorian.month;
    await _load();
  }

  // Brings the grid back to today's month.
  Future<void> goToToday() async {
    final current = state;
    if (current is! CalendarSuccess) return;
    _year = _mode == CalendarMode.hijri ? current.today.hijri.year : current.today.gregorian.year;
    _month = _mode == CalendarMode.hijri ? current.today.hijri.month : current.today.gregorian.month;
    await _load();
  }

  // Shifts the Hijri adjustment by the given days and redraws today and the month.
  Future<void> changeHijriOffset(int delta) async {
    final current = state;
    if (current is! CalendarSuccess) return;
    await _repo.saveHijriOffset(HijriOffsetParams(current.hijriOffset + delta));
    await _load();
  }

  // Loads today, the adjustment and the current month together.
  Future<void> _load() async {
    final today = await _repo.getToday();
    final offset = await _repo.getHijriOffset();
    final month = await _repo.getMonth(
      CalendarMonthParams(mode: _mode, year: _year, month: _month, weekStart: _weekStart),
    );
    if (isClosed) return;
    today.fold(
      (failure) => emit(CalendarError(failure.message)),
      (t) => offset.fold(
        (failure) => emit(CalendarError(failure.message)),
        (o) => month.fold(
          (failure) => emit(CalendarError(failure.message)),
          (m) => emit(CalendarSuccess(month: m, today: t, hijriOffset: o)),
        ),
      ),
    );
  }
}
