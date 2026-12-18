import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/ayah_search/data/requests_params/ayah_search_params.dart';
import 'package:mishkat/features/ayah_search/domain/repo/ayah_search_repo.dart';
import 'package:mishkat/features/ayah_search/presentation/cubit/ayah_search_state.dart';

// Searches the ayahs as the user types, waiting for a short pause between keystrokes.
class AyahSearchCubit extends Cubit<AyahSearchState> {
  final AyahSearchRepo _repo;
  Timer? _debounce;
  String _query = '';

  // Pause after the last keystroke before searching.
  static const Duration debounce = Duration(milliseconds: 300);

  // Creates the cubit with the search repository.
  AyahSearchCubit(this._repo) : super(const AyahSearchInitial());

  // Returns the cubit provided above the given context.
  static AyahSearchCubit get(BuildContext context) => BlocProvider.of(context);

  // Searches again after a short pause, so each keystroke does not start a search.
  void onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => search(query));
  }

  // Searches the ayahs for the given words right away.
  Future<void> search(String query) async {
    _debounce?.cancel();
    _query = query;
    final params = AyahSearchParams(query: query);
    if (!params.isSearchable) {
      if (isClosed) return;
      emit(const AyahSearchInitial());
      return;
    }
    if (isClosed) return;
    emit(const AyahSearchLoading());
    final result = await _repo.search(params);
    if (isClosed || query != _query) return;
    result.fold(
      (failure) => emit(AyahSearchError(failure.message)),
      (data) => emit(AyahSearchSuccess(data)),
    );
  }

  // Repeats the last search, after an error.
  Future<void> retry() => search(_query);

  // Stops a pending search before closing.
  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
