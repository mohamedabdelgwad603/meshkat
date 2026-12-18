import 'package:mishkat/features/ayah_search/data/models/uthmani_search_text.dart';

// One ayah of the search index with its place in the mushaf and its prepared text.
class AyahSearchEntryModel {
  final int surahNumber;
  final int ayahNumber;
  final int page;
  final UthmaniSearchText script;

  // Creates the entry.
  const AyahSearchEntryModel({
    required this.surahNumber,
    required this.ayahNumber,
    required this.page,
    required this.script,
  });

  // Builds a placeholder entry for Skeletonizer loading states.
  factory AyahSearchEntryModel.dummy() => AyahSearchEntryModel(
        surahNumber: 1,
        ayahNumber: 2,
        page: 1,
        script: UthmaniSearchText.parse('ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ'),
      );
}
