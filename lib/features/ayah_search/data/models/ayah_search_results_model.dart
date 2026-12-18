import 'package:mishkat/features/ayah_search/data/models/ayah_search_result_model.dart';

// The ayahs found for one search, in mushaf order.
class AyahSearchResultsModel {
  final String query;
  final List<AyahSearchResultModel> results;

  // Creates the results.
  const AyahSearchResultsModel({required this.query, required this.results});

  // Builds placeholder results for Skeletonizer loading states.
  factory AyahSearchResultsModel.dummy() =>
      AyahSearchResultsModel(query: '', results: List.generate(6, (_) => AyahSearchResultModel.dummy()));
}
