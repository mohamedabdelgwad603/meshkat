import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/quran_radio/data/datasources/quran_radio_data_source.dart';
import 'package:mishkat/features/quran_radio/data/repo_imp/quran_radio_repo_imp.dart';
import 'package:mishkat/features/quran_radio/domain/repo/quran_radio_repo.dart';
import 'package:mishkat/features/quran_radio/presentation/cubit/quran_radio_cubit.dart';

// Registers the live Quran radio dependencies; the cubit is shared so the home card and the screen agree.
void setupQuranRadioDi() {
  getIt.registerLazySingleton<QuranRadioDataSource>(() => QuranRadioDataSourceImp(getIt()));
  getIt.registerLazySingleton<QuranRadioRepo>(() => QuranRadioRepoImp(getIt()));
  getIt.registerLazySingleton(() => QuranRadioCubit(getIt(), getIt()));
}
