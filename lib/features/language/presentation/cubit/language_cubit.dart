import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/data/requests_params/select_edition_params.dart';
import 'package:mishkat/features/language/data/requests_params/select_language_params.dart';
import 'package:mishkat/features/language/domain/repo/language_repo.dart';
import 'package:mishkat/features/language/presentation/cubit/language_state.dart';

// Drives the language list: loading, searching, and saving the chosen language and translation.
class LanguageCubit extends Cubit<LanguageState> {
  final LanguageRepo _repo;

  // Creates the cubit with the language repository.
  LanguageCubit(this._repo) : super(const LanguageInitial());

  // Returns the cubit provided above the given context.
  static LanguageCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the languages and the saved choices.
  Future<void> load() async {
    if (isClosed) return;
    emit(const LanguageLoading());
    final languages = await _repo.getLanguages();
    final selection = await _repo.getSelection();
    if (isClosed) return;
    languages.fold(
      (failure) => emit(LanguageError(failure.message)),
      (list) => selection.fold(
        (failure) => emit(LanguageError(failure.message)),
        (s) => emit(LanguageSuccess(languages: list, selection: s)),
      ),
    );
  }

  // Filters the list by the typed text.
  void search(String query) {
    final current = state;
    if (current is! LanguageSuccess || isClosed) return;
    emit(current.copyWith(query: query));
  }

  // Saves the chosen language and returns it, so the caller can switch the interface.
  Future<AppLanguageModel?> selectLanguage(AppLanguageModel language) async {
    final current = state;
    if (current is! LanguageSuccess) return null;
    final result = await _repo.selectLanguage(SelectLanguageParams(language.code));
    if (isClosed) return null;
    return result.fold((failure) {
      emit(LanguageError(failure.message));
      return null;
    }, (_) {
      emit(current.copyWith(selection: current.selection.copyWith(languageCode: language.code, chosen: true)));
      return language;
    });
  }

  // Saves the translation chosen for the current language.
  Future<void> selectEdition(String editionKey) async {
    final current = state;
    final language = current is LanguageSuccess ? current.current : null;
    if (current is! LanguageSuccess || language == null) return;
    final result = await _repo.selectEdition(SelectEditionParams(languageCode: language.code, editionKey: editionKey));
    if (isClosed) return;
    result.fold(
      (failure) => emit(LanguageError(failure.message)),
      (_) => emit(current.copyWith(
        selection: current.selection.copyWith(
          editionByLanguage: {...current.selection.editionByLanguage, language.code: editionKey},
        ),
      )),
    );
  }
}
