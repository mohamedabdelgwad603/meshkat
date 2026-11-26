import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/alarm_kit_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_campaign_local_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_schedule_planner.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/lock_screen_data_source.dart';
import 'package:mishkat/features/fajr_campaign/data/repo_imp/fajr_campaign_repo_imp.dart';
import 'package:mishkat/features/fajr_campaign/domain/repo/fajr_campaign_repo.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_alarm_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_message_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_notifications_cubit.dart';
import 'package:mishkat/features/fajr_campaign/presentation/cubit/fajr_tracking_cubit.dart';

// Registers the Fajr campaign dependencies; the notifications and tracking cubits are shared app-wide.
void setupFajrCampaignDi() {
  getIt.registerLazySingleton<FajrCampaignLocalDataSource>(() => FajrCampaignLocalDataSourceImp(getIt()));
  getIt.registerLazySingleton<AlarmKitDataSource>(AlarmKitDataSourceImp.new);
  getIt.registerLazySingleton<LockScreenDataSource>(LockScreenDataSourceImp.new);
  getIt.registerLazySingleton(FajrSchedulePlanner.new);
  getIt.registerLazySingleton<FajrCampaignRepo>(
    () => FajrCampaignRepoImp(getIt(), getIt(), getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => FajrNotificationsCubit(getIt()));
  getIt.registerLazySingleton(() => FajrTrackingCubit(getIt()));
  getIt.registerFactory(() => FajrAlarmCubit(getIt()));
  getIt.registerFactory(() => FajrMessageCubit(getIt()));
}
