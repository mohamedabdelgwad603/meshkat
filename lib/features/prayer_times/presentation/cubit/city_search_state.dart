import 'package:equatable/equatable.dart';
import 'package:mishkat/features/prayer_times/data/models/city_model.dart';

// Base state of the city picker.
abstract class CitySearchState extends Equatable {
  // Creates the base state.
  const CitySearchState();

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [];
}

// The city list has not loaded yet.
class CitySearchInitial extends CitySearchState {
  // Creates the initial state.
  const CitySearchInitial();
}

// The city list is loading.
class CitySearchLoading extends CitySearchState {
  // Creates the loading state.
  const CitySearchLoading();
}

// Cities matching the current query, with the country names used to label them.
class CitySearchSuccess extends CitySearchState {
  final String query;
  final List<CityModel> cities;
  final CitiesDataModel data;

  // Creates the success state.
  const CitySearchSuccess({required this.query, required this.cities, required this.data});

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [query, cities.length, cities.isEmpty ? null : cities.first.id];
}

// The city list failed to load; message is a translation key.
class CitySearchError extends CitySearchState {
  final String message;

  // Creates the error state.
  const CitySearchError(this.message);

  // Lists the fields used for equality.
  @override
  List<Object?> get props => [message];
}
