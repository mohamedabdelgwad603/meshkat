import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/exceptions.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/core/utills/text_manager.dart';
import 'package:mishkat/features/language/data/datasources/language_local_data_source.dart';
import 'package:mishkat/features/quran_translation/data/datasources/quran_translation_local_data_source.dart';
import 'package:mishkat/features/quran_translation/data/datasources/quran_translation_remote_data_source.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';
import 'package:mishkat/features/quran_translation/data/requests_params/ayah_translation_params.dart';
import 'package:mishkat/features/quran_translation/domain/repo/quran_translation_repo.dart';

// Implementation of QuranTranslationRepo that reads saved surahs first and downloads missing ones from their source.
class QuranTranslationRepoImp implements QuranTranslationRepo {
  final QuranTranslationRemoteDataSource _remote;
  final QuranTranslationLocalDataSource _local;
  final LanguageLocalDataSource _languages;

  // Creates the repository with its data sources.
  QuranTranslationRepoImp(this._remote, this._local, this._languages);

  // Returns one ayah's translation, downloading its surah the first time.
  @override
  Future<Either<Failure, AyahTranslationModel>> getAyahTranslation(AyahTranslationParams params) =>
      safeExecute(request: () async {
        final edition = params.edition;
        var surah = await _local.readSurah(edition.key, edition.version, params.surah);
        if (surah == null) {
          surah = await _remote.getSurah(edition, params.surah);
          await _local.writeSurah(edition.key, edition.version, params.surah, surah);
        }
        for (final a in surah) {
          if (a.ayah == params.ayah) return a;
        }
        throw const CacheException(TextManager.translationLoadError);
      });

  // Refreshes the translations' versions and last updates from QuranEnc.com.
  @override
  Future<Either<Failure, void>> refreshEditions() =>
      safeExecute(request: () async => _languages.saveEditions(await _remote.getEditions()));
}
