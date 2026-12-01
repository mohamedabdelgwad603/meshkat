import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:mishkat/core/api/api_consumer.dart';
import 'package:mishkat/core/api/dio_consumer.dart';
import 'package:mishkat/core/services/audio/audio_player_service.dart';
import 'package:mishkat/core/services/dependancy_injection_methods/init_di.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';
import 'package:mishkat/core/services/notifications/push_notifications_service.dart';
import 'package:mishkat/features/fajr_campaign/data/datasources/fajr_background_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Registers shared infrastructure: storage, HTTP client, audio player, local and push notifications.
Future<void> setupCoreDi() async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => prefs);
  getIt.registerLazySingleton<CacheHelper>(() => CacheHelper(getIt()));
  getIt.registerLazySingleton<Dio>(Dio.new);
  getIt.registerLazySingleton<ApiConsumer>(() => DioConsumer(getIt()));
  final audio = AudioPlayerService();
  await audio.init();
  getIt.registerLazySingleton<AudioPlayerService>(() => audio);
  final notifications = LocalNotificationsService();
  final isArabic = (prefs.getString('locale') ?? 'ar').startsWith('ar');
  await notifications.init(
    onBackgroundAction: fajrNotificationBackgroundHandler,
    snoozeLabel: isArabic ? 'غفوة ٥ دقائق' : 'Snooze 5 min',
    enableAlarmLabel: isArabic ? 'اضبط منبّه الفجر' : 'Set the Fajr alarm',
  );
  getIt.registerLazySingleton<LocalNotificationsService>(() => notifications);
  getIt.registerLazySingleton<PushNotificationsService>(
    () => PushNotificationsService(FirebaseMessaging.instance, getIt(), getIt()),
  );
}
