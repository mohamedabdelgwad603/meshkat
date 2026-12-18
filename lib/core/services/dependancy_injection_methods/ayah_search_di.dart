import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/ayah_search/data/datasources/ayah_search_local_data_source.dart';
import 'package:mishkat/features/ayah_search/data/repo_imp/ayah_search_repo_imp.dart';
import 'package:mishkat/features/ayah_search/domain/repo/ayah_search_repo.dart';
import 'package:mishkat/features/ayah_search/presentation/cubit/ayah_search_cubit.dart';

// Registers the ayah search dependencies.
void setupAyahSearchDi() {
  getIt.registerLazySingleton<AyahSearchLocalDataSource>(() => AyahSearchLocalDataSourceImp(getIt()));
  getIt.registerLazySingleton<AyahSearchRepo>(() => AyahSearchRepoImp(getIt()));
  getIt.registerFactory(() => AyahSearchCubit(getIt()));
}
