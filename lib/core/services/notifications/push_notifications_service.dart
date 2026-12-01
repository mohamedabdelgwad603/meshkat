import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:mishkat/core/services/local_storage/cache_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:mishkat/core/services/notifications/local_notifications_service.dart';

// Receives Firebase Cloud Messaging messages and keeps the device subscribed to the right topics.
class PushNotificationsService {
  final FirebaseMessaging _messaging;
  final LocalNotificationsService _local;
  final CacheHelper _cache;

  // Topic every device joins, plus one topic per app language.
  static const String allTopic = 'all';
  static const List<String> languageTopics = ['ar', 'en'];

  // Creates the service with the messaging instance, the local notifications used in the foreground and the cache.
  PushNotificationsService(this._messaging, this._local, this._cache);

  // Whether the user allows the app's own notifications; on unless turned off in the settings.
  bool get enabled => _cache.readString(CacheKeys.appNotifications) != 'false';

  // Returns the news topic of a language: Arabic for Arabic, English for every other language.
  static String topicFor(String languageCode) => languageCode == 'ar' ? 'ar' : 'en';

  // Registers the device, shows messages while the app is open and joins the shared topic.
  Future<void> init() async {
    await _messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    if (defaultTargetPlatform == TargetPlatform.android) FirebaseMessaging.onMessage.listen(_showInForeground);
    if (kDebugMode) _messaging.onRegistered.listen((id) => debugPrint('FCM installation id: $id'));
    await _register();
    if (enabled) await _subscribe(allTopic);
  }

  // Subscribes to the news topic of the given language and leaves the others, or leaves all when turned off.
  Future<void> syncLanguage(String languageCode) async {
    final wanted = enabled ? topicFor(languageCode) : null;
    for (final topic in languageTopics) {
      topic == wanted ? await _subscribe(topic) : await _unsubscribe(topic);
    }
  }

  // Joins or leaves every news topic after the user turns the app's notifications on or off.
  Future<void> applyEnabled(String languageCode) async {
    enabled ? await _subscribe(allTopic) : await _unsubscribe(allTopic);
    await syncLanguage(languageCode);
  }

  // Shows an incoming message as a local notification, since Android hides them while the app is open.
  void _showInForeground(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null || !enabled) return;
    _local.showNow(
      id: message.hashCode,
      title: notification.title ?? '',
      body: notification.body ?? '',
    );
  }

  // Joins a topic, ignoring failures such as a missing APNs token on the simulator.
  Future<void> _subscribe(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
    } catch (e) {
      debugPrint('PushNotificationsService: could not subscribe to $topic: $e');
    }
  }

  // Leaves a topic, ignoring failures.
  Future<void> _unsubscribe(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
    } catch (e) {
      debugPrint('PushNotificationsService: could not unsubscribe from $topic: $e');
    }
  }

  // Registers this device with Firebase Cloud Messaging, ignoring failures such as having no network.
  Future<void> _register() async {
    try {
      await _messaging.register();
    } catch (e) {
      debugPrint('PushNotificationsService: could not register: $e');
    }
  }
}
