import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/language/data/datasources/language_local_data_source.dart';
import 'package:mishkat/features/language/data/repo_imp/language_repo_imp.dart';
import 'package:mishkat/features/language/domain/repo/language_repo.dart';
import 'package:mishkat/features/language/presentation/cubit/language_cubit.dart';

// Registers the language dependencies.
void setupLanguageDi() {
  getIt.registerLazySingleton<LanguageLocalDataSource>(() => LanguageLocalDataSourceImp(getIt()));
  getIt.registerLazySingleton<LanguageRepo>(() => LanguageRepoImp(getIt()));
  getIt.registerFactory(() => LanguageCubit(getIt()));
}
