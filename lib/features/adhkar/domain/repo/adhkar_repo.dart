import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/adhkar/data/models/dhikr_model.dart';
import 'package:mishkat/features/adhkar/data/requests_params/adhkar_params.dart';

// Contract for the adhkar.
abstract class AdhkarRepo {
  // Returns the adhkar of the requested set.
  Future<Either<Failure, List<DhikrModel>>> getAdhkar(AdhkarParams params);
}
