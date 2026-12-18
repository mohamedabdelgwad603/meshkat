import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/riwayat/data/datasources/riwaya_local_data_source.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya.dart';
import 'package:mishkat/features/riwayat/data/models/riwaya_mushaf_model.dart';
import 'package:mishkat/features/riwayat/domain/repo/riwayat_repo.dart';

// Reads the readings' mushafs from the bundled assets.
class RiwayatRepoImp implements RiwayatRepo {
  final RiwayaLocalDataSource _local;

  // Creates the repository with the local data source.
  RiwayatRepoImp(this._local);

  // Returns the whole mushaf of the given reading laid out page by page.
  @override
  Future<Either<Failure, RiwayaMushafModel>> getMushaf(Riwaya riwaya) =>
      safeExecute(request: () => _local.getMushaf(riwaya));
}
