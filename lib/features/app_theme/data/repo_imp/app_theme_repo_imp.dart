import 'package:dartz/dartz.dart';
import 'package:mishkat/core/errors/failure.dart';
import 'package:mishkat/core/errors/safe_execute.dart';
import 'package:mishkat/features/app_theme/data/datasources/app_theme_local_data_source.dart';
import 'package:mishkat/features/app_theme/data/models/app_theme_model.dart';
import 'package:mishkat/features/app_theme/data/requests_params/save_theme_params.dart';
import 'package:mishkat/features/app_theme/domain/repo/app_theme_repo.dart';

// Local implementation of AppThemeRepo.
class AppThemeRepoImp implements AppThemeRepo {
  final AppThemeLocalDataSource _local;

  // Creates the repository with its data source.
  AppThemeRepoImp(this._local);

  // Returns the saved scheme.
  @override
  Future<Either<Failure, AppThemeModel>> getTheme() => safeExecute(request: () async => _local.getTheme());

  // Saves the chosen scheme.
  @override
  Future<Either<Failure, void>> saveTheme(SaveThemeParams params) =>
      safeExecute(request: () => _local.saveTheme(params));
}
