import 'package:mishkat/features/ayah_search/data/models/uthmani_search_text.dart';

// The words typed to search the ayahs with.
class AyahSearchParams {
  final String query;

  // Fewest letters a search needs, so one letter does not list most of the Quran.
  static const int minLetters = 2;

  // Creates the params.
  const AyahSearchParams({required this.query});

  // Tells whether the typed text has enough letters to search.
  bool get isSearchable => UthmaniSearchText.letterCount(query) >= minLetters;

  // Serializes the params.
  Map<String, dynamic> toJson() => {'query': query};
}
