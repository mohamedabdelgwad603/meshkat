import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/utills/assets_manager.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_message_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_notification_texts_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_settings_model.dart';
import 'package:mishkat/features/fajr_campaign/data/models/fajr_tracking_model.dart';

// Stores the campaign settings, notification texts and prayed days on the device, and reads the bundled messages.
abstract class FajrCampaignLocalDataSource {
  // Returns the saved settings, or the defaults.
  FajrSettingsModel getSettings();

  // Saves the settings.
  Future<void> saveSettings(FajrSettingsModel settings);

  // Returns the saved notification texts, or Arabic fallbacks.
  FajrNotificationTextsModel getTexts();

  // Saves the notification texts.
  Future<void> saveTexts(FajrNotificationTextsModel texts);

  // Returns the prayed days and the challenge.
  FajrTrackingModel getTracking();

  // Saves the prayed days and the challenge.
  Future<void> saveTracking(FajrTrackingModel tracking);

  // Returns the bundled verses and hadiths about Fajr.
  Future<FajrMessagesModel> getMessages();
}

// SharedPreferences and asset implementation of FajrCampaignLocalDataSource.
class FajrCampaignLocalDataSourceImp implements FajrCampaignLocalDataSource {
  final CacheHelper _cache;
  Future<FajrMessagesModel>? _messages;

  // Creates the data source with the cache helper.
  FajrCampaignLocalDataSourceImp(this._cache);

  // Returns the saved settings, or the defaults.
  @override
  FajrSettingsModel getSettings() {
    final json = _cache.readJson(CacheKeys.fajrSettings);
    return json is Map<String, dynamic> ? FajrSettingsModel.fromJson(json) : const FajrSettingsModel();
  }

  // Saves the settings.
  @override
  Future<void> saveSettings(FajrSettingsModel settings) => _cache.saveJson(CacheKeys.fajrSettings, settings.toJson());

  // Returns the saved notification texts, or Arabic fallbacks.
  @override
  FajrNotificationTextsModel getTexts() {
    final json = _cache.readJson(CacheKeys.fajrTexts);
    return json is Map<String, dynamic>
        ? FajrNotificationTextsModel.fromJson(json)
        : FajrNotificationTextsModel.fallback();
  }

  // Saves the notification texts.
  @override
  Future<void> saveTexts(FajrNotificationTextsModel texts) => _cache.saveJson(CacheKeys.fajrTexts, texts.toJson());

  // Returns the prayed days and the challenge.
  @override
  FajrTrackingModel getTracking() {
    final days = _cache.readJson(CacheKeys.fajrPrayedDays);
    final challenge = _cache.readString(CacheKeys.fajrChallenge);
    return FajrTrackingModel.fromJson({'days': days is List ? days : const [], 'challengeStart': challenge});
  }

  // Saves the prayed days and the challenge.
  @override
  Future<void> saveTracking(FajrTrackingModel tracking) async {
    await _cache.saveJson(CacheKeys.fajrPrayedDays, (tracking.prayedDays.toList()..sort()));
    final start = tracking.challengeStart;
    if (start == null) {
      await _cache.remove(CacheKeys.fajrChallenge);
    } else {
      await _cache.saveString(CacheKeys.fajrChallenge, FajrTrackingModel.keyOf(start));
    }
  }

  // Returns the bundled verses and hadiths about Fajr.
  @override
  Future<FajrMessagesModel> getMessages() => _messages ??= rootBundle
      .loadString(AssetsManager.fajrMessages)
      .then((raw) => FajrMessagesModel.fromJson(jsonDecode(raw) as Map<String, dynamic>));
}
