import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/ayah_search/data/datasources/ayah_search_local_data_source.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_result_model.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_results_model.dart';
import 'package:mishkat/features/ayah_search/data/models/uthmani_search_text.dart';
import 'package:mishkat/features/ayah_search/data/requests_params/ayah_search_params.dart';
import 'package:mishkat/features/ayah_search/domain/repo/ayah_search_repo.dart';

// Searches the bundled Hafs text, ignoring marks and Uthmani spelling, and cuts long ayahs around the match.
class AyahSearchRepoImp implements AyahSearchRepo {
  final AyahSearchLocalDataSource _local;

  // Characters of context kept on each side of the match in long ayahs.
  static const int contextChars = 70;

  // Creates the repository with the index data source.
  AyahSearchRepoImp(this._local);

  // Returns the ayahs containing the typed words, in mushaf order.
  @override
  Future<Either<Failure, AyahSearchResultsModel>> search(AyahSearchParams params) => safeExecute(request: () async {
        final index = await _local.getIndex();
        final surahs = await _local.getSurahs();
        final query = UthmaniSearchText.normalizeQuery(params.query);
        final results = <AyahSearchResultModel>[];
        if (params.isSearchable) {
          for (final entry in index) {
            final match = entry.script.find(query);
            if (match == null) continue;
            final surah = surahs[entry.surahNumber];
            results.add(_result(
              text: entry.script.text,
              match: match,
              surahNumber: entry.surahNumber,
              ayahNumber: entry.ayahNumber,
              page: entry.page,
              surahName: surah?.shortName ?? '',
              surahEnglishName: surah?.englishName ?? '',
            ));
          }
        }
        return AyahSearchResultsModel(query: params.query, results: results);
      });

  // Builds one result, keeping whole words around the match when the ayah is long.
  AyahSearchResultModel _result({
    required String text,
    required (int, int) match,
    required int surahNumber,
    required int ayahNumber,
    required int page,
    required String surahName,
    required String surahEnglishName,
  }) {
    var from = 0;
    var to = text.length;
    if (match.$1 > contextChars) {
      final space = text.indexOf(' ', match.$1 - contextChars);
      if (space >= 0 && space < match.$1) from = space + 1;
    }
    if (text.length - match.$2 > contextChars) {
      final space = text.lastIndexOf(' ', match.$2 + contextChars);
      if (space >= match.$2) to = space;
    }
    return AyahSearchResultModel(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      page: page,
      surahName: surahName,
      surahEnglishName: surahEnglishName,
      snippet: text.substring(from, to),
      matchStart: match.$1 - from,
      matchEnd: match.$2 - from,
      cutBefore: from > 0,
      cutAfter: to < text.length,
    );
  }
}
