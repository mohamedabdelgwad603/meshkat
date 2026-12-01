import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/reminders/data/requests_params/app_notifications_params.dart';
import 'package:mishkat/features/reminders/data/requests_params/schedule_reminders_params.dart';
import 'package:mishkat/features/reminders/domain/repo/reminders_repo.dart';
import 'package:mishkat/features/reminders/presentation/cubit/reminders_state.dart';

// Schedules the five daily reminders and holds the switch that turns the app's notifications on or off.
class RemindersCubit extends Cubit<RemindersState> {
  final RemindersRepo _repo;
  bool _enabled = true;
  bool _blocked = false;

  // Creates the cubit with its repository.
  RemindersCubit(this._repo) : super(const RemindersInitial());

  // Returns the cubit provided above the given context.
  static RemindersCubit get(BuildContext context) => BlocProvider.of(context);

  // The last known switch value, kept while a change is in progress.
  bool get enabled => _enabled;

  // Reads whether the app's notifications are on and whether the device blocks them.
  Future<void> load() async {
    final result = await _repo.getEnabled();
    if (isClosed) return;
    result.fold((failure) => emit(RemindersError(failure.message)), (enabled) => _enabled = enabled);
    await refreshBlocked();
  }

  // Checks again whether the device blocks the app's notifications, for example after returning from its settings.
  Future<void> refreshBlocked() async {
    final allowed = await _repo.areAllowed();
    if (isClosed) return;
    _blocked = _enabled && !allowed.fold((_) => true, (a) => a);
    emit(RemindersSuccess(enabled: _enabled, blocked: _blocked));
  }

  // Opens this app's notification settings on the device.
  Future<void> openSettings() => _repo.openSettings();

  // Schedules every daily reminder with the given translated texts, unless the app's notifications are off.
  Future<void> scheduleDailyReminders(ScheduleRemindersParams params) async {
    final result = await _repo.scheduleDailyReminders(params);
    if (isClosed) return;
    result.fold((failure) => emit(RemindersError(failure.message)), (_) {});
    await refreshBlocked();
  }

  // Turns the app's notifications on or off and notes whether the device blocks them.
  Future<void> setEnabled(AppNotificationsParams params) async {
    _enabled = params.enabled;
    if (isClosed) return;
    emit(const RemindersLoading());
    final result = await _repo.setEnabled(params);
    if (isClosed) return;
    result.fold((failure) => emit(RemindersError(failure.message)), (allowed) {
      _blocked = params.enabled && !allowed;
      emit(RemindersSuccess(enabled: _enabled, blocked: _blocked));
    });
  }
}
