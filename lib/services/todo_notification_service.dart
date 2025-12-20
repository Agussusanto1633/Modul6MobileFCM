import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uuid/uuid.dart';
import '../controllers/notification_controller.dart';
import '../models/todo_model.dart';

/// Service untuk menangani notifikasi terkait operasi Todo
class TodoNotificationService {
  static final TodoNotificationService _instance =
      TodoNotificationService._internal();
  factory TodoNotificationService() => _instance;
  TodoNotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final Uuid _uuid = const Uuid();

  /// Initialize notification service
  Future<void> initialize() async {
    try {
      // Request permission untuk iOS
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

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ [TodoNotification] User granted permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ [TodoNotification] User granted provisional permission');
      } else {
        print(
          '❌ [TodoNotification] User declined or has not accepted permission',
        );
      }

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

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Get FCM token
      String? token = await _firebaseMessaging.getToken();
      print('📱 [TodoNotification] FCM Token: $token');

      // Configure foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Configure background messages
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      print('✅ [TodoNotification] Service initialized');
    } catch (e) {
      print('❌ [TodoNotification] Error initializing: $e');
    }
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print(
      '📨 [TodoNotification] Received foreground message: ${message.messageId}',
    );

    final notification = message.notification;
    if (notification != null) {
      _showLocalNotification(
        title: notification.title ?? 'Todo Notification',
        body: notification.body ?? '',
        data: message.data,
      );
    }

    // Save to notification history
    if (notification != null) {
      _saveNotificationToHistory(
        title: notification.title ?? 'Todo Notification',
        body: notification.body ?? '',
        data: message.data,
      );
    }













  }

  /// Handle message when app is opened from background
  void _handleMessageOpenedApp(RemoteMessage message) {
    print(
      '📱 [TodoNotification] App opened from notification: ${message.messageId}',
    );

    final notification = message.notification;
    if (notification != null) {
      _saveNotificationToHistory(
        title: notification.title ?? 'Todo Notification',
        body: notification.body ?? '',
        data: message.data,
        isRead: true,
      );
    }
  }

  /// Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    try {
      final AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'todo_notifications',
            'Todo Notifications',
            channelDescription: 'Notifications for todo operations',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            icon: '@mipmap/ic_launcher',
            largeIcon: const DrawableResourceAndroidBitmap(
              '@mipmap/ic_launcher',
            ),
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

      await _localNotifications.show(
        _hashCode,
        title,
        body,
        platformChannelSpecifics,
        payload: data.toString(),
      );
    } catch (e) {
      print('❌ [TodoNotification] Error showing local notification: $e');
    }
  }

  /// Save notification to history
  void _saveNotificationToHistory({
    required String title,
    required String body,
    required Map<String, dynamic> data,
    bool isRead = false,
  }) {
    try {
      final notificationController = Get.find<NotificationController>();
      notificationController.saveNotification(
        id: _uuid.v4(),
        title: title,
        body: body,
        data: data,
        timestamp: DateTime.now(),
        isRead: isRead,
        type: 'general', // Todo notifications use 'general' type
      );
    } catch (e) {
      print('❌ [TodoNotification] Error saving notification to history: $e');
    }
  }

  /// Send notification when todo is created
  Future<void> notifyTodoCreated(TodoModel todo) async {
    try {
      final title = '✅ Todo Ditambahkan';
      final body =
          '${todo.title}\n${todo.description.isNotEmpty ? todo.description : ""}';

      // Show immediate local notification
      await _showLocalNotification(
        title: title,
        body: body,
        data: {
          'type': 'todo_created',
          'todo_id': todo.id,
          'action': 'navigate_to_todos',
        },
      );

      // Save to notification history
      _saveNotificationToHistory(
        title: title,
        body: body,
        data: {'type': 'todo_created', 'todo_id': todo.id, 'screen': 'todos'},
      );

      print('✅ [TodoNotification] Notified todo created: ${todo.title}');
    } catch (e) {
      print('❌ [TodoNotification] Error notifying todo created: $e');
    }
  }

  /// Send notification when todo is updated
  Future<void> notifyTodoUpdated(TodoModel todo) async {
    try {
      final title = '📝 Todo Diperbarui';
      final body =
          '${todo.title}\n${todo.description.isNotEmpty ? todo.description : ""}';

      // Show immediate local notification
      await _showLocalNotification(
        title: title,
        body: body,
        data: {
          'type': 'todo_updated',
          'todo_id': todo.id,
          'action': 'navigate_to_todos',
        },
      );

      // Save to notification history
      _saveNotificationToHistory(
        title: title,
        body: body,
        data: {'type': 'todo_updated', 'todo_id': todo.id, 'screen': 'todos'},
      );

      print('✅ [TodoNotification] Notified todo updated: ${todo.title}');
    } catch (e) {
      print('❌ [TodoNotification] Error notifying todo updated: $e');
    }
  }

  /// Send notification when todo is deleted
  Future<void> notifyTodoDeleted(TodoModel todo) async {
    try {
      final title = '🗑️ Todo Dihapus';
      final body = 'Todo "${todo.title}" telah dihapus';

      // Show immediate local notification
      await _showLocalNotification(
        title: title,
        body: body,
        data: {
          'type': 'todo_deleted',
          'todo_id': todo.id,
          'action': 'navigate_to_todos',
        },
      );

      // Save to notification history
      _saveNotificationToHistory(
        title: title,
        body: body,
        data: {'type': 'todo_deleted', 'todo_id': todo.id, 'screen': 'todos'},
      );

      print('✅ [TodoNotification] Notified todo deleted: ${todo.title}');
    } catch (e) {
      print('❌ [TodoNotification] Error notifying todo deleted: $e');
    }
  }

  /// Send notification when todo is completed
  Future<void> notifyTodoCompleted(TodoModel todo) async {
    try {
      final title = '🎉 Todo Selesai!';
      final body = 'Selamat! Anda telah menyelesaikan: ${todo.title}';

      // Show immediate local notification
      await _showLocalNotification(
        title: title,
        body: body,
        data: {
          'type': 'todo_completed',
          'todo_id': todo.id,
          'action': 'navigate_to_todos',
        },
      );

      // Save to notification history
      _saveNotificationToHistory(
        title: title,
        body: body,
        data: {'type': 'todo_completed', 'todo_id': todo.id, 'screen': 'todos'},
      );

      print('✅ [TodoNotification] Notified todo completed: ${todo.title}');
    } catch (e) {
      print('❌ [TodoNotification] Error notifying todo completed: $e');
    }
  }

  /// Send notification when all todos are cleared
  Future<void> notifyAllTodosCleared() async {
    try {
      final title = '🧹 Semua Todo Dibersihkan';
      final body = 'Semua todo telah dihapus dari daftar';

      // Show immediate local notification
      await _showLocalNotification(
        title: title,
        body: body,
        data: {'type': 'all_todos_cleared', 'action': 'navigate_to_todos'},
      );

      // Save to notification history
      _saveNotificationToHistory(
        title: title,
        body: body,
        data: {'type': 'all_todos_cleared', 'screen': 'todos'},
      );

      print('✅ [TodoNotification] Notified all todos cleared');
    } catch (e) {
      print('❌ [TodoNotification] Error notifying all todos cleared: $e');
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    try {
      final payload = response.payload;
      if (payload != null) {
        print('📱 [TodoNotification] Notification tapped: $payload');

        // Navigate to todos page
        Get.toNamed('/todos');
      }
    } catch (e) {
      print('❌ [TodoNotification] Error handling notification tap: $e');
    }
  }

  /// Send test notification
  Future<void> sendTestNotification() async {
    try {
      final title = '🧪 Test Notifikasi Todo';
      final body = 'Ini adalah notifikasi test untuk sistem Todo';

      await _showLocalNotification(
        title: title,
        body: body,
        data: {'type': 'test', 'action': 'navigate_to_todos'},
      );

      _saveNotificationToHistory(
        title: title,
        body: body,
        data: {'type': 'test', 'screen': 'todos'},
      );

      print('✅ [TodoNotification] Test notification sent');
    } catch (e) {
      print('❌ [TodoNotification] Error sending test notification: $e');
    }
  }

  /// Get hash code for notification ID
  int get _hashCode => DateTime.now().millisecondsSinceEpoch % 100000;
}
