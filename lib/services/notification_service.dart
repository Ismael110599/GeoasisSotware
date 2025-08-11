// lib/services/notification_service.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/app_constants.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  final Map<String, DateTime> _lastNotificationTimes = {};

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings();

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _notificationsPlugin.initialize(initializationSettings);
      await _setupNotificationChannels();

      _isInitialized = true;
      debugPrint('📢 NotificationService initialized');
    } catch (e) {
      debugPrint('❌ Error initializing NotificationService: $e');
    }
  }

  Future<void> _setupNotificationChannels() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      description: AppConstants.notificationChannelDescription,
      importance: Importance.max,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<bool> requestNotificationPermissions() async {
    try {
      final result = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );

      final androidResult = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      return (result ?? false) || (androidResult ?? false);
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
      return false;
    }
  }

  Future<void> showEventActiveNotification({
    required String eventName,
    required String eventId,
  }) async {
    try {
      debugPrint('📢 Showing notification: Event $eventName active');
      await _triggerHapticFeedback('light');

      final androidDetails = AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.max,
        priority: Priority.high,
        ongoing: true,
        autoCancel: false,
      );

      final platformDetails = NotificationDetails(android: androidDetails);

      await _notificationsPlugin.show(
        AppConstants.eventActiveNotificationId,
        'Evento Activo: $eventName',
        'El seguimiento de asistencia está activo.',
        platformDetails,
        payload: 'evento/$eventId',
      );

      _logNotification('event_active', 'Event $eventName started - Tracking active');
    } catch (e) {
      debugPrint('❌ Error in showEventActiveNotification: $e');
    }
  }

  // ... (other show...Notification methods remain as stubs)

  Future<void> clearAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      debugPrint('🧹 All notifications cleared');
      _lastNotificationTimes.clear();
    } catch (e) {
      debugPrint('❌ Error in clearAllNotifications: $e');
    }
  }

  Future<void> cancelNotification(int notificationId) async {
    try {
      await _notificationsPlugin.cancel(notificationId);
      debugPrint('🗑️ Notification cancelled: $notificationId');
    } catch (e) {
      debugPrint('❌ Error cancelling notification: $e');
    }
  }

  void _logNotification(String type, String message) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    debugPrint('📢 [$timestamp] $type: $message');
  }

  bool _shouldThrottleNotification(String type, {required int seconds}) {
    final now = DateTime.now();
    final lastTime = _lastNotificationTimes[type];

    if (lastTime != null && now.difference(lastTime).inSeconds < seconds) {
      return true;
    }

    _lastNotificationTimes[type] = now;
    return false;
  }

  Future<void> _triggerHapticFeedback(String type) async {
    try {
      switch (type.toLowerCase()) {
        case 'light':
          await HapticFeedback.lightImpact();
          break;
        case 'medium':
          await HapticFeedback.mediumImpact();
          break;
        case 'heavy':
          await HapticFeedback.heavyImpact();
          break;
        case 'selection':
          await HapticFeedback.selectionClick();
          break;
        default:
          await HapticFeedback.lightImpact();
      }
      debugPrint('🔊 Haptic feedback executed: $type');
    } catch (e) {
      debugPrint('❌ Error in haptic feedback: $e');
    }
  }
}