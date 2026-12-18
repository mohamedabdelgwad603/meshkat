import 'package:equatable/equatable.dart';
import 'package:mishkat/features/ayah_search/data/models/ayah_search_results_model.dart';

// Base state of the ayah search.
abstract class AyahSearchState extends Equatable {
  // Creates the base state.
  const AyahSearchState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// Nothing typed yet, or too little to search.
class AyahSearchInitial extends AyahSearchState {
  // Creates the initial state.
  const AyahSearchInitial();
}

// Search is running.
class AyahSearchLoading extends AyahSearchState {
  // Creates the loading state.
  const AyahSearchLoading();
}

// Search finished with the ayahs found, possibly none.
class AyahSearchSuccess extends AyahSearchState {
  final AyahSearchResultsModel data;

  // Creates the success state.
  const AyahSearchSuccess(this.data);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [data];
}

// Search failed; message is a translation key.
class AyahSearchError extends AyahSearchState {
  final String message;

  // Creates the error state.
  const AyahSearchError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
