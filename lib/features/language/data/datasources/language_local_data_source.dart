import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/utills/assets_manager.dart';
import 'package:mishkat/features/language/data/models/app_language_model.dart';
import 'package:mishkat/features/language/data/models/language_selection_model.dart';
import 'package:mishkat/features/language/data/models/translation_edition_model.dart';
import 'package:mishkat/features/language/data/requests_params/select_edition_params.dart';
import 'package:mishkat/features/language/data/requests_params/select_language_params.dart';

// Reads the bundled languages and keeps the user's language and translation choices on the device.
abstract class LanguageLocalDataSource {
  // Returns every language, with translation details refreshed from QuranEnc when a newer list was saved.
  Future<List<AppLanguageModel>> getLanguages();

  // Returns the saved choices.
  Future<LanguageSelectionModel> getSelection();

  // Saves the chosen language and marks the first-launch choice as made.
  Future<void> selectLanguage(SelectLanguageParams params);

  // Saves the chosen translation of one language.
  Future<void> selectEdition(SelectEditionParams params);

  // Saves translation details fetched from QuranEnc so versions and dates stay current.
  Future<void> saveEditions(List<TranslationEditionModel> editions);
}

// Asset and local-storage implementation of LanguageLocalDataSource.
class LanguageLocalDataSourceImp implements LanguageLocalDataSource {
  // Key under which the localization package keeps the last interface language.
  static const String _savedInterfaceKey = 'locale';

  final CacheHelper _cache;
  final Future<String> Function(String path) _loadAsset;
  List<AppLanguageModel>? _bundled;

  // Creates the data source; the asset loader can be replaced in tests.
  LanguageLocalDataSourceImp(this._cache, {Future<String> Function(String path)? loadAsset})
      : _loadAsset = loadAsset ?? rootBundle.loadString;

  // Returns every language, with translation details refreshed from QuranEnc when a newer list was saved.
  @override
  Future<List<AppLanguageModel>> getLanguages() async {
    final bundled = _bundled ??= [
      for (final l in (jsonDecode(await _loadAsset(AssetsManager.languages))['languages'] as List<dynamic>))
        AppLanguageModel.fromJson(l as Map<String, dynamic>),
    ];
    final saved = {
      for (final e in (_cache.readJson(CacheKeys.translationEditions) as List<dynamic>? ?? const []))
        (e as Map<String, dynamic>)['key'] as String: TranslationEditionModel.fromJson(e),
    };
    if (saved.isEmpty) return bundled;
    return [
      for (final l in bundled)
        AppLanguageModel(
          code: l.code,
          nativeName: l.nativeName,
          englishName: l.englishName,
          rtl: l.rtl,
          hasInterface: l.hasInterface,
          editions: [for (final e in l.editions) saved[e.key] ?? e],
        ),
    ];
  }

  // Returns the saved choices; people who used the app before keep their interface language without being asked again.
  @override
  Future<LanguageSelectionModel> getSelection() async {
    final json = _cache.readJson(CacheKeys.languageSelection);
    if (json is Map<String, dynamic>) return LanguageSelectionModel.fromJson(json);
    final previous = _cache.readString(_savedInterfaceKey);
    if (previous != null && previous.isNotEmpty) {
      return LanguageSelectionModel(
        languageCode: previous.split(RegExp('[_-]')).first,
        chosen: true,
        editionByLanguage: const {},
      );
    }
    return LanguageSelectionModel.dummy();
  }

  // Saves the chosen language and marks the first-launch choice as made.
  @override
  Future<void> selectLanguage(SelectLanguageParams params) async {
    final current = await getSelection();
    await _cache.saveJson(
        CacheKeys.languageSelection, current.copyWith(languageCode: params.code, chosen: true).toJson());
  }

  // Saves the chosen translation of one language.
  @override
  Future<void> selectEdition(SelectEditionParams params) async {
    final current = await getSelection();
    await _cache.saveJson(
      CacheKeys.languageSelection,
      current
          .copyWith(editionByLanguage: {...current.editionByLanguage, params.languageCode: params.editionKey}).toJson(),
    );
  }

  // Saves translation details fetched from QuranEnc so versions and dates stay current.
  @override
  Future<void> saveEditions(List<TranslationEditionModel> editions) =>
      _cache.saveJson(CacheKeys.translationEditions, [for (final e in editions) e.toJson()]);
}
