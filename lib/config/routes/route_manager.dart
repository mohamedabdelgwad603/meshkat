import 'package:flutter/material.dart';
import 'package:mishkat/config/routes/page_name.dart';
import 'package:mishkat/config/routes/route_arguments.dart';
import 'package:mishkat/features/adhkar/presentation/screens/adhkar_screen.dart';
import 'package:mishkat/features/adhkar/presentation/screens/sleep_adhkar_screen.dart';
import 'package:mishkat/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:mishkat/features/classic_recitations/data/models/classic_track_model.dart';
import 'package:mishkat/features/classic_recitations/presentation/screens/classic_recitations_screen.dart';
import 'package:mishkat/features/quran_radio/presentation/screens/quran_radio_screen.dart';
import 'package:mishkat/features/language/presentation/screens/language_screen.dart';
import 'package:mishkat/features/fajr_campaign/presentation/screens/fajr_alarm_screen.dart';
import 'package:mishkat/features/fajr_campaign/presentation/screens/fajr_campaign_screen.dart';
import 'package:mishkat/features/fajr_campaign/presentation/screens/fajr_notifications_screen.dart';
import 'package:mishkat/features/hifz/data/requests_params/hifz_session_params.dart';
import 'package:mishkat/features/hifz/presentation/screens/hifz_session_screen.dart';
import 'package:mishkat/features/hifz/presentation/screens/hifz_setup_screen.dart';
import 'package:mishkat/features/hifz/presentation/screens/hifz_test_screen.dart';
import 'package:mishkat/features/layout/presentation/screens/main_layout_screen.dart';
import 'package:mishkat/features/mutashabihat/presentation/screens/mutashabih_phrase_screen.dart';
import 'package:mishkat/features/mutashabihat/presentation/screens/mutashabihat_browse_screen.dart';
import 'package:mishkat/features/mutashabihat/presentation/screens/mutashabihat_screen.dart';
import 'package:mishkat/features/player/presentation/screens/player_screen.dart';
import 'package:mishkat/features/prayer_times/presentation/screens/prayer_settings_screen.dart';
import 'package:mishkat/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:mishkat/features/reader/presentation/screens/reader_screen.dart';
import 'package:mishkat/features/riwayat/presentation/screens/riwaya_reader_screen.dart';
import 'package:mishkat/features/ayah_search/presentation/screens/ayah_search_screen.dart';
import 'package:mishkat/features/settings/presentation/screens/credits_screen.dart';
import 'package:mishkat/features/splash/presentation/screens/splash_screen.dart';
import 'package:mishkat/features/tafsir/presentation/screens/tafsir_screen.dart';

// Resolves route names to screens with a shared transition.
class RouteManager {
  RouteManager._();

  // Builds the route for the requested page name.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case PageName.splash:
        return _getPageTransition(const SplashScreen(), settings);
      case PageName.mainLayout:
        return _getPageTransition(const MainLayoutScreen(), settings);
      case PageName.reader:
        return _getPageTransition(ReaderScreen(args: settings.arguments as ReaderArgs), settings);
      case PageName.riwayaReader:
        return _getPageTransition(RiwayaReaderScreen(args: settings.arguments as RiwayaReaderArgs), settings);
      case PageName.ayahSearch:
        return _getPageTransition(
            AyahSearchScreen(args: settings.arguments as AyahSearchArgs? ?? const AyahSearchArgs()), settings);
      case PageName.tafsir:
        return _getPageTransition(TafsirScreen(args: settings.arguments as TafsirArgs), settings);
      case PageName.player:
        final args = settings.arguments as PlayerArgs?;
        return _getPageTransition(PlayerScreen(args: args), settings, fromBottom: true);
      case PageName.credits:
        return _getPageTransition(const CreditsScreen(), settings);
      case PageName.hifz:
        return _getPageTransition(HifzSetupScreen(args: settings.arguments as HifzArgs?), settings);
      case PageName.hifzSession:
        return _getPageTransition(HifzSessionScreen(params: settings.arguments as HifzSessionParams), settings);
      case PageName.hifzTest:
        return _getPageTransition(HifzTestScreen(params: settings.arguments as HifzSessionParams), settings);
      case PageName.mutashabihat:
        return _getPageTransition(MutashabihatScreen(args: settings.arguments as MutashabihatArgs), settings);
      case PageName.mutashabihatBrowse:
        return _getPageTransition(const MutashabihatBrowseScreen(), settings);
      case PageName.fajrCampaign:
        return _getPageTransition(const FajrCampaignScreen(), settings);
      case PageName.fajrNotifications:
        return _getPageTransition(const FajrNotificationsScreen(), settings);
      case PageName.fajrAlarm:
        return _getPageTransition(FajrAlarmScreen(payload: settings.arguments as String?), settings, fromBottom: true);
      case PageName.adhkar:
        return _getPageTransition(const AdhkarScreen(), settings);
      case PageName.sleepAdhkar:
        return _getPageTransition(const SleepAdhkarScreen(), settings);
      case PageName.calendar:
        return _getPageTransition(const CalendarScreen(), settings);
      case PageName.classicRecitations:
        return _getPageTransition(
            ClassicRecitationsScreen(initialKind: settings.arguments as ClassicTrackKind?), settings);
      case PageName.quranRadio:
        return _getPageTransition(const QuranRadioScreen(), settings);
      case PageName.language:
        return _getPageTransition(
          LanguageScreen(args: settings.arguments as LanguageArgs? ?? const LanguageArgs()),
          settings,
        );
      case PageName.prayerTimes:
        return _getPageTransition(const PrayerTimesScreen(), settings);
      case PageName.prayerSettings:
        return _getPageTransition(const PrayerSettingsScreen(), settings);
      case PageName.mutashabihPhrase:
        return _getPageTransition(MutashabihPhraseScreen(args: settings.arguments as MutashabihPhraseArgs), settings);
      default:
        return _getPageTransition(const MainLayoutScreen(), settings);
    }
  }

  // Wraps a screen in a fade-and-slide page transition.
  static PageRouteBuilder<dynamic> _getPageTransition(Widget screen, RouteSettings settings, {bool fromBottom = false}) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => screen,
      transitionsBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final begin = fromBottom ? const Offset(0, 0.12) : Offset(isRtl ? -0.08 : 0.08, 0);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(position: Tween(begin: begin, end: Offset.zero).animate(curved), child: child),
        );
      },
    );
  }
}
