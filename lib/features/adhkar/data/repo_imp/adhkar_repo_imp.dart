import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/adhkar/data/datasources/adhkar_local_data_source.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';
import 'package:mishkat/features/adhkar/domain/repo/adhkar_repo.dart';

// Asset implementation of AdhkarRepo.
class AdhkarRepoImp implements AdhkarRepo {
  final AdhkarLocalDataSource _local;

  // Creates the repository with its data source.
  AdhkarRepoImp(this._local);

  // Returns the adhkar of the requested set.
  @override
  Future<Either<Failure, List<DhikrModel>>> getAdhkar(AdhkarParams params) =>
      safeExecute(request: () => _local.getAdhkar(params));
}
