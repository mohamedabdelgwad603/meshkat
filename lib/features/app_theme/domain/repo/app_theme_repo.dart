import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/features/app_theme/data/models/app_theme_model.dart';
import 'package:mishkat/features/app_theme/data/requests_params/save_theme_params.dart';

// Contract for the saved light or dark colour scheme.
abstract class AppThemeRepo {
  // Returns the saved scheme.
  Future<Either<Failure, AppThemeModel>> getTheme();

  // Saves the chosen scheme.
  Future<Either<Failure, void>> saveTheme(SaveThemeParams params);
}
