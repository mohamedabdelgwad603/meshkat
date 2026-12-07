import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_background_actions.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_notification_texts_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_state.dart';

// App-wide holder of the campaign's notification switches; every change reschedules on the device.
class FajrNotificationsCubit extends Cubit<FajrNotificationsState> {
  final FajrCampaignRepo _repo;

  // Creates the cubit with the campaign repository.
  FajrNotificationsCubit(this._repo) : super(const FajrNotificationsInitial());

  // Returns the cubit provided above the given context.
  static FajrNotificationsCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the settings and the platform status.
  Future<void> load() async {
    if (isClosed) return;
    if (state is FajrNotificationsInitial) emit(const FajrNotificationsLoading());
    final status = await _repo.getStatus();
    if (isClosed) return;
    final previous = state;
    status.fold(
      (failure) => emit(FajrNotificationsError(failure.message)),
      (status) => emit(FajrNotificationsSuccess(FajrNotificationsData(
        settings: _repo.getSettings(),
        status: status,
        alarmKitDenied: previous is FajrNotificationsSuccess && previous.data.alarmKitDenied,
        notificationsAsked: previous is FajrNotificationsSuccess && previous.data.notificationsAsked,
      ))),
    );
  }

  // Applies new settings, asking for the permissions they need first, and reschedules.
  Future<void> update(FajrSettingsModel settings) async {
    final current = state;
    if (current is! FajrNotificationsSuccess) return;
    final previous = current.data.settings;
    _emit(current.data.copyWith(settings: settings));
    if (settings.anyEnabled && !previous.anyEnabled) await _repo.requestNotificationPermission();
    var alarmKitDenied = current.data.alarmKitDenied;
    if (settings.alarmEnabled && !previous.alarmEnabled && current.data.status.alarmKitAvailable) {
      alarmKitDenied = !await _repo.requestAlarmKitPermission();
    }
    final result = await _repo.saveSettings(settings);
    if (isClosed) return;
    result.fold((failure) => emit(FajrNotificationsError(failure.message)), (_) {});
    await load();
    final latest = state;
    if (latest is FajrNotificationsSuccess) _emit(latest.data.copyWith(alarmKitDenied: alarmKitDenied));
  }

  // Saves the translated notification texts and reschedules with them.
  Future<void> saveTexts(FajrNotificationTextsModel texts) => _repo.saveTexts(texts);

  // Refreshes the permission warnings at once, then reschedules every campaign notification, which can take a while.
  Future<void> sync() async {
    await load();
    await _repo.sync();
  }

  // Opens the Android exact-alarm screen, then refreshes the warnings and reschedules with exact timing.
  Future<void> allowExactAlarms() async {
    await _repo.requestExactAlarms();
    await sync();
  }

  // Opens the app's page in the system settings.
  Future<void> openSystemSettings() => _repo.openSystemSettings();

  // Shows the system notification prompt the first time, then opens the settings when it was already answered.
  Future<void> allowNotifications() async {
    final current = state;
    if (current is! FajrNotificationsSuccess) return;
    if (current.data.notificationsAsked) {
      await _repo.openSystemSettings();
    } else {
      _emit(current.data.copyWith(notificationsAsked: true));
      await _repo.requestNotificationPermission();
    }
    await sync();
  }

  // Asks for AlarmKit permission again, opening the settings when it was refused, then refreshes.
  Future<void> allowAlarmKit() async {
    final current = state;
    if (current is! FajrNotificationsSuccess) return;
    final granted = await _repo.requestAlarmKitPermission();
    if (!granted) await _repo.openSystemSettings();
    _emit(current.data.copyWith(alarmKitDenied: !granted));
    await sync();
  }

  // Runs a notification button tapped while the app is open, then refreshes the settings.
  Future<void> handleAction(String? actionId, String? payload) async {
    await runFajrNotificationAction(_repo, actionId, payload);
    await load();
  }

  // Emits new data unless the cubit is closed.
  void _emit(FajrNotificationsData data) {
    if (isClosed) return;
    emit(FajrNotificationsSuccess(data));
  }
}
