import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';

// Contract for reading the mushaf in the readings other than Hafs.
abstract class RiwayatRepo {
  // Returns the whole mushaf of the given reading laid out page by page.
  Future<Either<Failure, RiwayaMushafModel>> getMushaf(Riwaya riwaya);
}
