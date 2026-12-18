import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/riwayat/data/datasources/riwaya_local_data_source.dart';
import 'package:mishkat/features/riwayat/data/repo_imp/riwayat_repo_imp.dart';
import 'package:mishkat/features/riwayat/domain/repo/riwayat_repo.dart';
import 'package:mishkat/features/riwayat/presentation/cubit/riwaya_reader_cubit.dart';

// Registers the dependencies of the mushaf in the readings other than Hafs.
void setupRiwayatDi() {
  getIt.registerLazySingleton<RiwayaLocalDataSource>(() => RiwayaLocalDataSourceImp());
  getIt.registerLazySingleton<RiwayatRepo>(() => RiwayatRepoImp(getIt()));
  getIt.registerFactory(() => RiwayaReaderCubit(getIt()));
}
