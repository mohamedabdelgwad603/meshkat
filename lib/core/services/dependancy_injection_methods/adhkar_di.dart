import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/adhkar/data/datasources/adhkar_local_data_source.dart';
import 'package:mishkat/features/adhkar/data/repo_imp/adhkar_repo_imp.dart';
import 'package:mishkat/features/adhkar/domain/repo/adhkar_repo.dart';
import 'package:mishkat/features/adhkar/presentation/cubit/adhkar_cubit.dart';

// Registers the adhkar dependencies.
void setupAdhkarDi() {
  getIt.registerLazySingleton<AdhkarLocalDataSource>(AdhkarLocalDataSourceImp.new);
  getIt.registerLazySingleton<AdhkarRepo>(() => AdhkarRepoImp(getIt()));
  getIt.registerFactory(() => AdhkarCubit(getIt()));
}
