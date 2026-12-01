import 'package:mishkat/features/language/data/models/translation_edition_model.dart';

// Which ayah to translate, and in which translation and version.
class AyahTranslationParams {
  final TranslationEditionModel edition;
  final int surah;
  final int ayah;

  // Creates the params.
  const AyahTranslationParams({required this.edition, required this.surah, required this.ayah});

  // Serializes the params.
  Map<String, dynamic> toJson() => {'edition': edition.key, 'version': edition.version, 'surah': surah, 'ayah': ayah};
}
