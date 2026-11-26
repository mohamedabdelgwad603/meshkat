import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/prayer_times/data/datasources/cities_local_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/device_location_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_calculator_data_source.dart';
import 'package:mishkat/features/prayer_times/data/datasources/prayer_times_local_data_source.dart';
import 'package:mishkat/features/prayer_times/data/repo_imp/prayer_times_repo_imp.dart';
import 'package:mishkat/features/prayer_times/domain/repo/prayer_times_repo.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/city_search_cubit.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';

// Registers the prayer-times dependencies; the cubit is shared app-wide.
void setupPrayerTimesDi() {
  getIt.registerLazySingleton<PrayerTimesLocalDataSource>(() => PrayerTimesLocalDataSourceImp(getIt()));
  getIt.registerLazySingleton<DeviceLocationDataSource>(DeviceLocationDataSourceImp.new);
  getIt.registerLazySingleton<CitiesLocalDataSource>(CitiesLocalDataSourceImp.new);
  getIt.registerLazySingleton<PrayerTimesCalculatorDataSource>(PrayerTimesCalculatorDataSourceImp.new);
  getIt.registerLazySingleton<PrayerTimesRepo>(() => PrayerTimesRepoImp(getIt(), getIt(), getIt(), getIt()));
  getIt.registerLazySingleton(() => PrayerTimesCubit(getIt()));
  getIt.registerFactory(() => CitySearchCubit(getIt()));
}
