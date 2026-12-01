import 'package:mishkat/core/api/api_consumer.dart';
import 'package:mishkat/core/api/end_points.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';

// Fetches Quran translations from QuranEnc.com, and from Quran.com for languages QuranEnc.com lacks.
abstract class QuranTranslationRemoteDataSource {
  // Returns every ayah of a surah in the given translation.
  Future<List<AyahTranslationModel>> getSurah(TranslationEditionModel edition, int surah);

  // Returns the current list of translations with their versions and last updates.
  Future<List<TranslationEditionModel>> getEditions();
}

// API implementation of QuranTranslationRemoteDataSource.
class QuranTranslationRemoteDataSourceImp implements QuranTranslationRemoteDataSource {
  final ApiConsumer _apiConsumer;

  // Creates the data source with the shared API consumer.
  QuranTranslationRemoteDataSourceImp(this._apiConsumer);

  // Returns every ayah of a surah in the given translation, from the site that serves it.
  @override
  Future<List<AyahTranslationModel>> getSurah(TranslationEditionModel edition, int surah) async {
    final quranComId = edition.quranComId;
    if (quranComId != null) {
      final response = await _apiConsumer.get(EndPoints.quranComTranslation(quranComId, surah));
      final ayahs = response['translations'] as List<dynamic>;
      return [
        for (var i = 0; i < ayahs.length; i++)
          AyahTranslationModel(
            surah: surah,
            ayah: i + 1,
            text: (ayahs[i] as Map<String, dynamic>)['text'] as String? ?? '',
            footnotes: '',
          ),
      ];
    }
    final response = await _apiConsumer.get(EndPoints.quranEncSurah(edition.key, surah));
    return [
      for (final a in response['result'] as List<dynamic>) AyahTranslationModel.fromJson(a as Map<String, dynamic>),
    ];
  }

  // Returns the current list of translations with their versions and last updates.
  @override
  Future<List<TranslationEditionModel>> getEditions() async {
    final response = await _apiConsumer.get(EndPoints.quranEncTranslations);
    return [
      for (final e in response['translations'] as List<dynamic>)
        TranslationEditionModel.fromJson(e as Map<String, dynamic>),
    ];
  }
}
