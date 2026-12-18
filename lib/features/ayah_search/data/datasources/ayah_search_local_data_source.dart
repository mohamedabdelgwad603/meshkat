import 'package:flutter/foundation.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_entry_model.dart';
import 'package:mishkat/features/ayah_search/data/models/uthmani_search_text.dart';
import 'package:mishkat/features/reader/data/datasources/mushaf_script_local_data_source.dart';
import 'package:mishkat/features/reader/data/models/mushaf_surah_model.dart';

// Builds the search index from the bundled Hafs mushaf text.
abstract class AyahSearchLocalDataSource {
  // Returns every ayah prepared for searching, in mushaf order.
  Future<List<AyahSearchEntryModel>> getIndex();

  // Returns the mushaf surahs by number, for their names.
  Future<Map<int, MushafSurahModel>> getSurahs();
}

// Mushaf implementation of AyahSearchLocalDataSource that prepares the index once, off the UI thread.
class AyahSearchLocalDataSourceImp implements AyahSearchLocalDataSource {
  final MushafScriptLocalDataSource _mushaf;
  Future<List<AyahSearchEntryModel>>? _index;

  // Creates the data source with the mushaf text source.
  AyahSearchLocalDataSourceImp(this._mushaf);

  // Returns every ayah prepared for searching, keeping a failed build from being remembered.
  @override
  Future<List<AyahSearchEntryModel>> getIndex() => _index ??= _buildIndex().catchError((Object e, StackTrace s) {
        _index = null;
        Error.throwWithStackTrace(e, s);
      });

  // Returns the mushaf surahs by number, for their names.
  @override
  Future<Map<int, MushafSurahModel>> getSurahs() async =>
      {for (final s in (await _mushaf.getMushaf()).surahs) s.number: s};

  // Reads the 114 surahs and prepares their ayahs in a background isolate.
  Future<List<AyahSearchEntryModel>> _buildIndex() async {
    final rows = <(int, int, int, String)>[];
    for (var surah = 1; surah <= 114; surah++) {
      final ayahs = await _mushaf.getSurahScript(surah);
      for (var i = 0; i < ayahs.length; i++) {
        rows.add((surah, i + 1, ayahs[i].page, ayahs[i].text));
      }
    }
    return compute(_prepare, rows);
  }

  // Prepares each ayah's text for searching.
  static List<AyahSearchEntryModel> _prepare(List<(int, int, int, String)> rows) => [
        for (final r in rows)
          AyahSearchEntryModel(surahNumber: r.$1, ayahNumber: r.$2, page: r.$3, script: UthmaniSearchText.parse(r.$4)),
      ];
}
