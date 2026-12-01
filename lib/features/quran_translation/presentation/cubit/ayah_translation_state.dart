import 'package:equatable/equatable.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';

// Base state of an ayah's translation; Initial also means there is no translation to show, as for Arabic.
abstract class AyahTranslationState extends Equatable {
  // Creates the base state.
  const AyahTranslationState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// No translation is shown.
class AyahTranslationInitial extends AyahTranslationState {
  // Creates the initial state.
  const AyahTranslationInitial();
}

// The translation is loading.
class AyahTranslationLoading extends AyahTranslationState {
  // Creates the loading state.
  const AyahTranslationLoading();
}

// The translation is ready with its language and source.
class AyahTranslationSuccess extends AyahTranslationState {
  final AyahTranslationModel translation;
  final TranslationEditionModel edition;
  final AppLanguageModel language;

  // Creates the success state.
  const AyahTranslationSuccess({required this.translation, required this.edition, required this.language});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [translation, edition, language.code];
}

// The translation failed to load; message is a translation key.
class AyahTranslationError extends AyahTranslationState {
  final String message;

  // Creates the error state.
  const AyahTranslationError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
