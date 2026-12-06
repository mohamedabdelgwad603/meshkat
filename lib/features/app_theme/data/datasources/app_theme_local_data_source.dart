import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/features/app_theme/data/models/app_theme_model.dart';
import 'package:mishkat/features/app_theme/data/requests_params/save_theme_params.dart';

// Keeps the chosen light or dark colour scheme on the device.
abstract class AppThemeLocalDataSource {
  // Returns the saved scheme.
  AppThemeModel getTheme();

  // Saves the chosen scheme.
  Future<void> saveTheme(SaveThemeParams params);
}

// Local-storage implementation of AppThemeLocalDataSource.
class AppThemeLocalDataSourceImp implements AppThemeLocalDataSource {
  final CacheHelper _cache;

  // Creates the data source.
  AppThemeLocalDataSourceImp(this._cache);

  // Returns the saved scheme, or an empty choice when nothing was saved.
  @override
  AppThemeModel getTheme() {
    final json = _cache.readJson(CacheKeys.appTheme);
    return json is Map<String, dynamic> ? AppThemeModel.fromJson(json) : const AppThemeModel();
  }

  // Saves the chosen scheme.
  @override
  Future<void> saveTheme(SaveThemeParams params) => _cache.saveJson(CacheKeys.appTheme, params.toJson());
}
