import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:mishkat/app.dart';
import 'package:mishkat/core/utills/interface_languages.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/services/notifications/push_notifications_service.dart';
import 'package:mishkat/features/app_theme/presentation/cubit/app_theme_cubit.dart';
import 'package:mishkat/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:mishkat/features/mutashabihat/presentation/cubit/mutashabihat_index_cubit.dart';
import 'package:mishkat/features/reader/domain/repo/reader_repo.dart';
import 'package:mishkat/features/reflections/presentation/cubit/reflections_cubit.dart';
import 'package:mishkat/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:mishkat/firebase_options.dart';

// Initializes Firebase, background audio, localization and dependencies, then starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.mishkat.quran.audio',
    androidNotificationChannelName: 'Quran recitation',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/ic_notification',
  );
  await EasyLocalization.ensureInitialized();
  await initDi();
  await getIt<AppThemeCubit>().load();
  getIt<BookmarksCubit>().load();
  getIt<ReflectionsCubit>().load();
  getIt<MutashabihatIndexCubit>().load();
  getIt<SettingsCubit>().load();
  getIt<PushNotificationsService>().init();
  getIt<ReaderRepo>().preloadMushaf();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    EasyLocalization(
      supportedLocales: [for (final code in interfaceLanguages) Locale(code)],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      useFallbackTranslations: true,
      child: const MishkatApp(),
    ),
  );
}
