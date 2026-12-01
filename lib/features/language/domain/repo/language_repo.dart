import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/data/models/language_selection_model.dart';
import 'package:mishkat/features/language/data/requests_params/select_edition_params.dart';
import 'package:mishkat/features/language/data/requests_params/select_language_params.dart';

// Contract for the app languages and the chosen Quran translation.
abstract class LanguageRepo {
  // Returns every language with its translations.
  Future<Either<Failure, List<AppLanguageModel>>> getLanguages();

  // Returns the saved choices.
  Future<Either<Failure, LanguageSelectionModel>> getSelection();

  // Saves the chosen language.
  Future<Either<Failure, void>> selectLanguage(SelectLanguageParams params);

  // Saves the chosen translation of one language.
  Future<Either<Failure, void>> selectEdition(SelectEditionParams params);
}
