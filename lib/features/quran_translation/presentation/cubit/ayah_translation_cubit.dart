import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/language/domain/repo/language_repo.dart';
import 'package:mishkat/features/quran_translation/data/requests_params/ayah_translation_params.dart';
import 'package:mishkat/features/quran_translation/domain/repo/quran_translation_repo.dart';
import 'package:mishkat/features/quran_translation/presentation/cubit/ayah_translation_state.dart';

// Loads the translation of the selected ayah in the user's language from QuranEnc.com.
class AyahTranslationCubit extends Cubit<AyahTranslationState> {
  // Whether the translations' versions were refreshed during this run of the app.
  static bool _editionsRefreshed = false;

  final QuranTranslationRepo _repo;
  final LanguageRepo _languages;
  int _surah = 0;
  int _ayah = 0;

  // Creates the cubit with the translation and language repositories.
  AyahTranslationCubit(this._repo, this._languages) : super(const AyahTranslationInitial());

  // Returns the cubit provided above the given context.
  static AyahTranslationCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads one ayah's translation in the chosen language and translation, or shows nothing when the language has none.
  Future<void> load(int surah, int ayah) async {
    _surah = surah;
    _ayah = ayah;
    if (!_editionsRefreshed) {
      _editionsRefreshed = true;
      _repo.refreshEditions();
    }
    final languages = await _languages.getLanguages();
    final selection = await _languages.getSelection();
    if (isClosed) return;
    final language = languages.fold((_) => null, (list) {
      final code = selection.fold((_) => 'ar', (s) => s.languageCode);
      for (final l in list) {
        if (l.code == code) return l;
      }
      return null;
    });
    if (language == null || language.editions.isEmpty) {
      emit(const AyahTranslationInitial());
      return;
    }
    final chosen = selection.fold((_) => null, (s) => s.editionByLanguage[language.code]);
    final edition = language.editions.firstWhere((e) => e.key == chosen, orElse: () => language.editions.first);
    emit(const AyahTranslationLoading());
    final result = await _repo.getAyahTranslation(
      AyahTranslationParams(edition: edition, surah: surah, ayah: ayah),
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(AyahTranslationError(failure.message)),
      (t) => emit(AyahTranslationSuccess(translation: t, edition: edition, language: language)),
    );
  }

  // Loads the same ayah again after a failure.
  Future<void> retry() => load(_surah, _ayah);
}
