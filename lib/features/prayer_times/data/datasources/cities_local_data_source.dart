import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mishkat/core/utills/assets_manager.dart';
import 'package:mishkat/core/utills/functions/normalize_search.dart';
import 'package:mishkat/features/prayer_times/data/models/city_model.dart';

// Reads the bundled GeoNames city list used when the user picks a city or to find the country of a position.
abstract class CitiesLocalDataSource {
  // Returns every bundled city with the country names.
  Future<CitiesDataModel> getCities();

  // Returns the bundled city closest to the given point, with its distance in kilometres.
  Future<(CityModel, double)> nearest(double latitude, double longitude);

  // Returns up to [limit] cities whose Arabic, English or country name contains the query.
  Future<List<CityModel>> search(String query, {int limit = 60});
}

// Asset implementation of CitiesLocalDataSource that parses the file once off the UI thread.
class CitiesLocalDataSourceImp implements CitiesLocalDataSource {
  Future<CitiesDataModel>? _data;
  Future<Map<int, String>>? _searchText;

  // Returns every bundled city with the country names.
  @override
  Future<CitiesDataModel> getCities() => _data ??= _load();

  // Returns the bundled city closest to the given point, with its distance in kilometres.
  @override
  Future<(CityModel, double)> nearest(double latitude, double longitude) async {
    final cities = (await getCities()).cities;
    CityModel? best;
    var bestDistance = double.infinity;
    for (final city in cities) {
      final d = haversineKm(latitude, longitude, city.latitude, city.longitude);
      if (d < bestDistance) {
        bestDistance = d;
        best = city;
      }
    }
    return (best!, bestDistance);
  }

  // Returns up to [limit] cities whose Arabic, English or country name contains the query.
  @override
  Future<List<CityModel>> search(String query, {int limit = 60}) async {
    final data = await getCities();
    final words = normalizeSearch(query).split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return data.cities.take(limit).toList();
    final text = await (_searchText ??= compute(_buildSearchText, data));
    return data.cities.where((c) => words.every(text[c.id]!.contains)).take(limit).toList();
  }

  // Joins each city's names and country names into one normalized string for searching.
  static Map<int, String> _buildSearchText(CitiesDataModel data) => {
        for (final c in data.cities)
          c.id: normalizeSearch(
            '${c.nameAr} ${c.nameEn} ${data.countryName(c.countryCode, true)} ${data.countryName(c.countryCode, false)}',
          ),
      };

  // Reads the asset and parses it in a background isolate.
  static Future<CitiesDataModel> _load() async => compute(_parse, await rootBundle.loadString(AssetsManager.cities));

  // Parses the cities JSON.
  static CitiesDataModel _parse(String raw) => CitiesDataModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

// Returns the great-circle distance between two points in kilometres.
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) + cos(rad(lat1)) * cos(rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return 2 * earthRadiusKm * asin(min(1, sqrt(a)));
}
