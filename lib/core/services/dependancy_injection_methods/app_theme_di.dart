import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/app_theme/data/datasources/app_theme_local_data_source.dart';
import 'package:mishkat/features/app_theme/data/repo_imp/app_theme_repo_imp.dart';
import 'package:mishkat/features/app_theme/domain/repo/app_theme_repo.dart';
import 'package:mishkat/features/app_theme/presentation/cubit/app_theme_cubit.dart';

// Registers the colour scheme dependencies; the cubit is shared app-wide.
void setupAppThemeDi() {
  getIt.registerLazySingleton<AppThemeLocalDataSource>(() => AppThemeLocalDataSourceImp(getIt()));
  getIt.registerLazySingleton<AppThemeRepo>(() => AppThemeRepoImp(getIt()));
  getIt.registerLazySingleton(() => AppThemeCubit(getIt()));
}
