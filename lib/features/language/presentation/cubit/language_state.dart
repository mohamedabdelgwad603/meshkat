import 'package:equatable/equatable.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/data/models/language_selection_model.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';

// Base state of the language choice.
abstract class LanguageState extends Equatable {
  // Creates the base state.
  const LanguageState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The languages have not loaded yet.
class LanguageInitial extends LanguageState {
  // Creates the initial state.
  const LanguageInitial();
}

// The languages are loading.
class LanguageLoading extends LanguageState {
  // Creates the loading state.
  const LanguageLoading();
}

// The languages, the saved choices and the search text are available.
class LanguageSuccess extends LanguageState {
  final List<AppLanguageModel> languages;
  final LanguageSelectionModel selection;
  final String query;

  // Creates the success state.
  const LanguageSuccess({required this.languages, required this.selection, this.query = ''});

  // Returns the languages whose names or code match the search text.
  List<AppLanguageModel> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return languages;
    return [
      for (final l in languages)
        if (l.nativeName.toLowerCase().contains(q) || l.englishName.toLowerCase().contains(q) || l.code == q) l,
    ];
  }

  // Returns the chosen language.
  AppLanguageModel? get current {
    for (final l in languages) {
      if (l.code == selection.languageCode) return l;
    }
    return null;
  }

  // Returns the translation used for the chosen language, if it has any.
  TranslationEditionModel? get currentEdition {
    final language = current;
    if (language == null || language.editions.isEmpty) return null;
    final key = selection.editionByLanguage[language.code];
    return language.editions.firstWhere((e) => e.key == key, orElse: () => language.editions.first);
  }

  // Returns a copy with the given fields replaced.
  LanguageSuccess copyWith({LanguageSelectionModel? selection, String? query}) =>
      LanguageSuccess(languages: languages, selection: selection ?? this.selection, query: query ?? this.query);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [languages, selection, query];
}

// The languages failed to load; message is a translation key.
class LanguageError extends LanguageState {
  final String message;

  // Creates the error state.
  const LanguageError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
