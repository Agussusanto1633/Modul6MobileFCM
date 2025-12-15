import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../controllers/notification_controller.dart';
import 'package:uuid/uuid.dart';

/// Simplified Notification Handler untuk Todo App
class TodoNotificationHandler {
  static final TodoNotificationHandler _instance =
      TodoNotificationHandler._internal();
  factory TodoNotificationHandler() => _instance;
  TodoNotificationHandler._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotification =
      FlutterLocalNotificationsPlugin();
  final Uuid _uuid = const Uuid();

  /// Initialize notification system
  Future<void> initialize() async {
    try {
      print('📱 [TodoNotificationHandler] Initializing...');

      // Initialize local notifications
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      await _localNotification.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Request permission
      NotificationSettings settings = await _firebaseMessaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          );

      print(
        '📋 [TodoNotificationHandler] Permission: ${settings.authorizationStatus}',
      );

      // Get FCM token
      String? token = await _firebaseMessaging.getToken();
      print('🔑 [TodoNotificationHandler] FCM Token: $token');

      print('✅ [TodoNotificationHandler] Initialized successfully');
    } catch (e) {
      print('❌ [TodoNotificationHandler] Error initializing: $e');
    }
  }

  /// Show local notification
  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    try {
      print('🔔 [TodoNotificationHandler] Showing notification: $title');

      final AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'todo_notifications',
            'Todo Notifications',
            channelDescription: 'Notifications for todo operations',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            icon: '@mipmap/ic_launcher',
            styleInformation: BigTextStyleInformation(body),
            // 🔥 TAMBAH CUSTOM SOUND
            playSound: true,
            sound: RawResourceAndroidNotificationSound('md'),
          );

      const DarwinNotificationDetails iOSPlatformChannelSpecifics =
          DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            // 🔥 TAMBAH CUSTOM SOUND UNTUK iOS
            sound: 'md.mp3',
          );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      await _localNotification.show(
        DateTime.now().millisecondsSinceEpoch % 100000,
        title,
        body,
        platformChannelSpecifics,
        payload: 'todo_notification',
      );

      // Save to notification history
      _saveNotificationToHistory(title, body);

      print('✅ [TodoNotificationHandler] Notification shown successfully');
    } catch (e) {
      print('❌ [TodoNotificationHandler] Error showing notification: $e');
      rethrow;
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    try {
      print(
        '📱 [TodoNotificationHandler] Notification tapped: ${response.payload}',
      );
      // Navigate to todos page if needed
      if (response.payload == 'todo_notification') {
        Get.toNamed('/todos');
      }
    } catch (e) {
      print('❌ [TodoNotificationHandler] Error handling notification tap: $e');
    }
  }

  /// Test notification
  Future<void> sendTestNotification() async {
    await showNotification(
      title: '🧪 Test Notifikasi Todo',
      body: 'Ini adalah notifikasi test untuk sistem Todo',
    );
  }

  /// Save notification to history
  void _saveNotificationToHistory(String title, String body) {
    try {
      final notificationController = Get.find<NotificationController>();
      notificationController.saveNotification(
        id: _uuid.v4(),
        title: title,
        body: body,
        data: {'screen': 'todos'},
        timestamp: DateTime.now(),
        isRead: false,
        type: 'general', // Todo notifications use 'general' type
      );
      print('💾 [TodoNotificationHandler] Notification saved to history');
    } catch (e) {
      print('⚠️ [TodoNotificationHandler] Could not save to history: $e');
    }
  }
}
