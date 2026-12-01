import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/features/quran_translation/data/datasources/quran_translation_local_data_source.dart';
import 'package:mishkat/features/quran_translation/data/datasources/quran_translation_remote_data_source.dart';
import 'package:mishkat/features/quran_translation/data/repo_imp/quran_translation_repo_imp.dart';
import 'package:mishkat/features/quran_translation/domain/repo/quran_translation_repo.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_cubit.dart';

// Registers the Quran translation dependencies.
void setupQuranTranslationDi() {
  getIt.registerLazySingleton<QuranTranslationRemoteDataSource>(() => QuranTranslationRemoteDataSourceImp(getIt()));
  getIt.registerLazySingleton<QuranTranslationLocalDataSource>(QuranTranslationLocalDataSourceImp.new);
  getIt.registerLazySingleton<QuranTranslationRepo>(() => QuranTranslationRepoImp(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => AyahTranslationCubit(getIt(), getIt()));
}
