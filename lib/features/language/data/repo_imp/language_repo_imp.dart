import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/language/data/datasources/language_local_data_source.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/data/models/language_selection_model.dart';
import 'package:mishkat/features/language/data/requests_params/select_edition_params.dart';
import 'package:mishkat/features/language/data/requests_params/select_language_params.dart';
import 'package:mishkat/features/language/domain/repo/language_repo.dart';

// Local implementation of LanguageRepo.
class LanguageRepoImp implements LanguageRepo {
  final LanguageLocalDataSource _local;

  // Creates the repository with its data source.
  LanguageRepoImp(this._local);

  // Returns every language with its translations.
  @override
  Future<Either<Failure, List<AppLanguageModel>>> getLanguages() => safeExecute(request: _local.getLanguages);

  // Returns the saved choices.
  @override
  Future<Either<Failure, LanguageSelectionModel>> getSelection() => safeExecute(request: _local.getSelection);

  // Saves the chosen language.
  @override
  Future<Either<Failure, void>> selectLanguage(SelectLanguageParams params) =>
      safeExecute(request: () => _local.selectLanguage(params));

  // Saves the chosen translation of one language.
  @override
  Future<Either<Failure, void>> selectEdition(SelectEditionParams params) =>
      safeExecute(request: () => _local.selectEdition(params));
}
