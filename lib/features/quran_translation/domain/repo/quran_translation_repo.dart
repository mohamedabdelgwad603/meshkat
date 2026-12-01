import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/quran_translation/data/models/ayah_translation_model.dart';
import 'package:mishkat/features/quran_translation/data/requests_params/ayah_translation_params.dart';

// Contract for the translations of the Quran's meanings from QuranEnc.com.
abstract class QuranTranslationRepo {
  // Returns one ayah's translation, downloading its surah the first time.
  Future<Either<Failure, AyahTranslationModel>> getAyahTranslation(AyahTranslationParams params);

  // Refreshes the translations' versions and last updates from QuranEnc.com.
  Future<Either<Failure, void>> refreshEditions();
}
