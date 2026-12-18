import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_results_model.dart';
import 'package:mishkat/features/ayah_search/data/requests_params/ayah_search_params.dart';

// Searches the words of the Quran.
abstract class AyahSearchRepo {
  // Returns the ayahs containing the typed words, in mushaf order.
  Future<Either<Failure, AyahSearchResultsModel>> search(AyahSearchParams params);
}
