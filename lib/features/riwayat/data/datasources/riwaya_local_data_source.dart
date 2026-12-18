import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';

// Reads the bundled King Fahd Complex page layouts of the readings other than Hafs.
abstract class RiwayaLocalDataSource {
  // Returns the whole mushaf of the given reading laid out page by page.
  Future<RiwayaMushafModel> getMushaf(Riwaya riwaya);
}

// Asset implementation of RiwayaLocalDataSource that reads each reading once and keeps it in memory.
class RiwayaLocalDataSourceImp implements RiwayaLocalDataSource {
  final Map<Riwaya, Future<RiwayaMushafModel>> _mushafs = {};

  // Returns the whole mushaf of the given reading laid out page by page.
  @override
  Future<RiwayaMushafModel> getMushaf(Riwaya riwaya) =>
      _mushafs[riwaya] ??= _load(riwaya).catchError((Object error, StackTrace stackTrace) => _forget(riwaya, error, stackTrace));

  // Clears a failed load so the next request tries again, then rethrows the error.
  Never _forget(Riwaya riwaya, Object error, StackTrace stackTrace) {
    _mushafs.remove(riwaya);
    Error.throwWithStackTrace(error, stackTrace);
  }

  // Reads the reading's page layout and parses it off the UI thread.
  static Future<RiwayaMushafModel> _load(Riwaya riwaya) async =>
      compute(_parse, (await rootBundle.loadString(riwaya.asset), riwaya));

  // Parses the page layout JSON.
  static RiwayaMushafModel _parse((String, Riwaya) raw) =>
      RiwayaMushafModel.fromJson(jsonDecode(raw.$1) as Map<String, dynamic>, raw.$2);
}
