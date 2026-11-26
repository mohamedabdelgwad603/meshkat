import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mishkat/core/utills/assets_manager.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Reads the morning, evening or sleep adhkar from the bundled JSON files.
abstract class AdhkarLocalDataSource {
  // Returns the adhkar of the requested set in order.
  Future<List<DhikrModel>> getAdhkar(AdhkarParams params);
}

// Asset implementation of AdhkarLocalDataSource.
class AdhkarLocalDataSourceImp implements AdhkarLocalDataSource {
  // Returns the adhkar of the requested set in order.
  @override
  Future<List<DhikrModel>> getAdhkar(AdhkarParams params) async {
    final json = jsonDecode(await rootBundle.loadString(_path(params.kind))) as Map<String, dynamic>;
    return [for (final item in json['items'] as List<dynamic>) DhikrModel.fromJson(item as Map<String, dynamic>)];
  }

  // Returns the bundled file of the given set.
  static String _path(AdhkarKind kind) {
    switch (kind) {
      case AdhkarKind.morning:
        return AssetsManager.morningAdhkar;
      case AdhkarKind.evening:
        return AssetsManager.eveningAdhkar;
      case AdhkarKind.sleep:
        return AssetsManager.sleepAdhkar;
    }
  }
}
