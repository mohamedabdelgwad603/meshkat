import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat/features/prayer_times/domain/repo/prayer_times_repo.dart';
import 'package:mishkat/features/prayer_times/presentation/cubit/city_search_state.dart';

// Searches the bundled cities by Arabic or English name or by country.
class CitySearchCubit extends Cubit<CitySearchState> {
  final PrayerTimesRepo _repo;
  int _request = 0;

  // Creates the cubit with the prayer-times repository.
  CitySearchCubit(this._repo) : super(const CitySearchInitial());

  // Returns the cubit provided above the given context.
  static CitySearchCubit get(BuildContext context) => BlocProvider.of(context);

  // Loads the city list and shows the largest cities.
  Future<void> load() => search('');

  // Shows the cities matching the query, ignoring answers to older queries.
  Future<void> search(String query) async {
    final request = ++_request;
    if (state is CitySearchInitial && !isClosed) emit(const CitySearchLoading());
    final data = await _repo.getCities();
    final result = await _repo.searchCities(query);
    if (isClosed || request != _request) return;
    data.fold(
      (failure) => emit(CitySearchError(failure.message)),
      (cities) => result.fold(
        (failure) => emit(CitySearchError(failure.message)),
        (matches) => emit(CitySearchSuccess(query: query, cities: matches, data: cities)),
      ),
    );
  }
}
