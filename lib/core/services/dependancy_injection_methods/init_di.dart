import 'package:get_it/get_it.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/adhkar_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/calendar_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/classic_recitations_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/quran_radio_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/language_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/quran_translation_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/app_theme_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/app_update_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/bookmarks_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/core_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/fajr_campaign_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/hifz_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/home_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/mutashabihat_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/player_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/prayer_times_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/reader_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/riwayat_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/ayah_search_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/reflections_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/reminders_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/settings_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/splash_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/surahs_di.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/tafsir_di.dart';

final GetIt getIt = GetIt.instance;

// Registers every dependency by calling each feature's DI setup.
Future<void> initDi() async {
  await setupCoreDi();
  setupSurahsDi();
  setupBookmarksDi();
  setupReflectionsDi();
  setupReaderDi();
  setupRiwayatDi();
  setupAyahSearchDi();
  setupTafsirDi();
  setupPlayerDi();
  setupHomeDi();
  setupSettingsDi();
  setupSplashDi();
  setupRemindersDi();
  setupAppUpdateDi();
  setupHifzDi();
  setupMutashabihatDi();
  setupPrayerTimesDi();
  setupFajrCampaignDi();
  setupAdhkarDi();
  setupCalendarDi();
  setupLanguageDi();
  setupQuranTranslationDi();
  setupClassicRecitationsDi();
  setupQuranRadioDi();
  setupAppThemeDi();
}
