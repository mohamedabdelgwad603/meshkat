import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mishkat/features/calendar/data/datasources/ramadan_reminders_data_source.dart';
import 'package:mishkat/features/calendar/data/repo_imp/calendar_repo_imp.dart';
import 'package:mishkat/features/calendar/domain/repo/calendar_repo.dart';
import 'package:mishkat/features/calendar/presentation/cubit/calendar_cubit.dart';
import 'package:mishkat/features/calendar/presentation/cubit/ramadan_countdown_cubit.dart';
import 'package:mishkat/features/calendar/presentation/cubit/today_date_cubit.dart';

// Registers the calendar dependencies.
void setupCalendarDi() {
  getIt.registerLazySingleton<CalendarLocalDataSource>(() => CalendarLocalDataSourceImp(getIt()));
  getIt.registerLazySingleton<RamadanRemindersDataSource>(() => RamadanRemindersDataSourceImp(getIt(), getIt()));
  getIt.registerLazySingleton<CalendarRepo>(() => CalendarRepoImp(getIt(), getIt()));
  getIt.registerFactory(() => CalendarCubit(getIt()));
  getIt.registerFactory(() => TodayDateCubit(getIt()));
  getIt.registerFactory(() => RamadanCountdownCubit(getIt()));
}
