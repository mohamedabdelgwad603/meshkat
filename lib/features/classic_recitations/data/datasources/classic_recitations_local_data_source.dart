import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mishkat/core/utills/assets_manager.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_reciter_model.dart';

// Reads the timeless recitations from the bundled section file.
abstract class ClassicRecitationsLocalDataSource {
  // Returns the reciters with their recordings.
  Future<List<ClassicReciterModel>> getReciters();
}

// Asset implementation of ClassicRecitationsLocalDataSource.
class ClassicRecitationsLocalDataSourceImp implements ClassicRecitationsLocalDataSource {
  final Future<String> Function(String path) _loadAsset;

  // Creates the data source; the asset loader can be replaced in tests.
  ClassicRecitationsLocalDataSourceImp({Future<String> Function(String path)? loadAsset})
      : _loadAsset = loadAsset ?? rootBundle.loadString;

  // Returns the reciters with their recordings.
  @override
  Future<List<ClassicReciterModel>> getReciters() async {
    final json = jsonDecode(await _loadAsset(AssetsManager.classicRecitations)) as Map<String, dynamic>;
    return [
      for (final r in json['reciters'] as List<dynamic>) ClassicReciterModel.fromJson(r as Map<String, dynamic>),
    ];
  }
}
