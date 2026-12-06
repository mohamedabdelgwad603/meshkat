import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/classic_recitations/data/datasources/classic_downloads_data_source.dart';
import 'package:mishkat/features/classic_recitations/data/datasources/classic_recitations_local_data_source.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_downloads_usage_cubit.dart';
import 'package:mishkat/features/classic_recitations/data/repo_imp/classic_recitations_repo_imp.dart';
import 'package:mishkat/features/classic_recitations/domain/repo/classic_recitations_repo.dart';
import 'package:mishkat/features/classic_recitations/presentation/cubit/classic_recitations_cubit.dart';

// Registers the timeless recitations dependencies; the main cubit is shared so playback and downloads survive leaving the screen.
void setupClassicRecitationsDi() {
  getIt.registerLazySingleton<ClassicRecitationsLocalDataSource>(ClassicRecitationsLocalDataSourceImp.new);
  getIt.registerLazySingleton<ClassicDownloadsDataSource>(() => ClassicDownloadsDataSourceImp(getIt()));
  getIt.registerLazySingleton<ClassicRecitationsRepo>(() => ClassicRecitationsRepoImp(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => ClassicDownloadsUsageCubit(getIt()));
  getIt.registerLazySingleton(() => ClassicRecitationsCubit(getIt(), getIt()));
}
