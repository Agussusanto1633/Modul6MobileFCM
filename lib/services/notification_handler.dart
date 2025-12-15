import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_model.dart';
import '../controllers/notification_controller.dart';

// Top-level function for background message handling
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔔 Pesan diterima di background: ${message.notification?.title}');

  // Initialize local notifications for background
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Initialize untuk background
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Show notification dengan custom sound
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
        'channel_notification',
        'High Importance Notification',
        channelDescription: 'Used For Notification',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('md'),
      );

  const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);

  await flutterLocalNotificationsPlugin.show(
    message.notification?.hashCode ?? DateTime.now().millisecond,
    message.notification?.title ?? 'No Title',
    message.notification?.body ?? '',
    platformChannelSpecifics,
    payload: jsonEncode(message.toMap()),
  );

  // Save notification to local storage for history
  try {
    final controller = Get.put(NotificationController(), permanent: true);

    await controller.saveNotification(
      id: const Uuid().v4(),
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: false,
      type: NotificationHandler._getNotificationType(message.data),
    );
    print('✅ Notifikasi berhasil disimpan ke riwayat');
  } catch (e) {
    print('❌ Error menyimpan notifikasi background: $e');
  }
}

class NotificationHandler {
  static final NotificationHandler _instance = NotificationHandler._internal();
  factory NotificationHandler() => _instance;
  NotificationHandler._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotification = FlutterLocalNotificationsPlugin();

  // Android Notification Channel
  final _androidChannel = const AndroidNotificationChannel(
    'channel_notification',
    'High Importance Notification',
    description: 'Used For Notification',
    importance: Importance.high,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('md'),
  );

  Future<void> initPushNotification() async {
    print('🚀 Initializing Firebase Push Notifications...');

    // Initialize NotificationController
    Get.put(NotificationController(), permanent: true);

    // Create notification channel dengan custom sound
    final platform = _localNotification.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await platform?.createNotificationChannel(_androidChannel);

    try {
      // Request permission for iOS
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      print('📋 Izin notifikasi: ${settings.authorizationStatus}');

      // Get FCM Token
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        print('🔑 FCM Token: $token');
        // TODO: Send this token to your backend
      }

      // Check for initial message (app opened from notification when terminated)
      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        print('🎯 App dibuka dari notifikasi (terminated state)');
        _handleNotificationOpened(initialMessage);
      }

      // Handle messages when app is in background but opened
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🎯 App dibuka dari notifikasi (background state)');
        _handleNotificationOpened(message);
      });

      // Handle messages when app is in foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print('🔔 Pesan diterima di foreground: ${message.notification?.title}');
        _handleForegroundMessage(message);
      });

      // Register background message handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      print('✅ Firebase Push Notifications initialized successfully');
    } catch (e) {
      print('❌ Error initializing Firebase Messaging: $e');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    print('📱 Notifikasi foreground:');
    print('   Title: ${notification.title}');
    print('   Body: ${notification.body}');
    print('   Data: ${message.data}');

    // Save to notification history
    final controller = Get.find<NotificationController>();
    controller.saveNotification(
      id: const Uuid().v4(),
      title: notification.title ?? 'No Title',
      body: notification.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: false,
      type: NotificationHandler._getNotificationType(message.data),
    );

    // Show LOCAL notification with custom sound for Firebase push messages
    _localNotification.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          icon: '@mipmap/ic_launcher',
          // Gunakan custom sound untuk Firebase push notification
          sound: RawResourceAndroidNotificationSound('md'),
          playSound: true,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.toMap()),
    );

    // Juga tampilkan snackbar
    Get.snackbar(
      notification.title ?? 'Notifikasi Baru',
      notification.body ?? '',
      backgroundColor: NotificationHandler._getNotificationColor(message.data['type']),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      icon: Icon(NotificationHandler._getNotificationIcon(message.data['type']), color: Colors.white),
      onTap: (snack) {
        _navigateBasedOnNotification(message.data);
      },
    );
  }

  void _handleNotificationOpened(RemoteMessage message) {
    print('🎯 Notifikasi dibuka:');
    print('   Title: ${message.notification?.title}');
    print('   Data: ${message.data}');

    // Mark as read and save to history
    final controller = Get.find<NotificationController>();
    controller.saveNotification(
      id: const Uuid().v4(),
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: true,
      type: NotificationHandler._getNotificationType(message.data),
    );



    // Navigate based on notification data
    _navigateBasedOnNotification(message.data);
  }

  void _navigateBasedOnNotification(Map<String, dynamic> data) {
    final String? targetScreen = data['screen'];
    final String? orderId = data['order_id'];
    final String? promoId = data['promo_id'];

    print('🧭 Navigating based on data: $data');

    if (targetScreen != null) {
      switch (targetScreen) {
        case 'order_detail':
          if (orderId != null) {
            print('📦 Navigating to order detail: $orderId');
            Get.toNamed('/order', arguments: orderId);
          }
          break;
        case 'orders':
          print('📋 Navigating to orders list');
          Get.toNamed('/orders');
          break;
        case 'promo_detail':
          if (promoId != null) {
    







        print('🎉 Navigating to promo detail: $promoId');
            // Assuming you have a promo route, adjust if needed
            // Get.toNamed('/promo', arguments: promoId);
          }
          break;
        case 'notifications':
          print('🔔 Navigating to notifications history');
          Get.toNamed('/notifications');
          break;
        default:
          print('🏠 Default navigation to notifications');
          Get.toNamed('/notifications');
      }
    } else if (orderId != null) {
      print('📦 Default navigation to order detail: $orderId');
      Get.toNamed('/order', arguments: orderId);
    } else {
      print('🏠 Fallback navigation to notifications');
      Get.toNamed('/notifications');
    }
  }

  // Helper methods
  static String _getNotificationType(Map<String, dynamic> data) {
    if (data['type'] != null) return data['type'] as String;
    if (data['screen'] != null) {
      switch (data['screen']) {
        case 'order_detail':
        case 'orders':
          return 'order';
        case 'promo_detail':
          return 'promo';
        default:
          return 'general';
      }
    }
    return 'general';
  }

  static Color _getNotificationColor(String? type) {
    switch (type) {
      case 'order':
        return Colors.blue;
      case 'promo':
        return Colors.orange;
      case 'system':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static IconData _getNotificationIcon(String? type) {
    switch (type) {
      case 'order':
        return Icons.inventory_2_outlined;
      case 'promo':
        return Icons.local_offer_outlined;
      case 'system':
        return Icons.settings_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  // Method to get current FCM token
  Future<String?> getFCMToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }

  // Method to subscribe to topics
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Subscribed to topic: $topic');
    } catch (e) {
      print('❌ Error subscribing to topic $topic: $e');
    }
  }

  // Method to unsubscribe from topics
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      print('❌ Error unsubscribing from topic $topic: $e');
    }
  }

  Future<void> initLocalNotification() async {
    tz.initializeTimeZones();
    try {
      // Handle compatibility with different flutter_timezone versions
      final dynamic localTimezone = await FlutterTimezone.getLocalTimezone();
      String timeZoneName;
      if (localTimezone is String) {
        timeZoneName = localTimezone;
      } else {
        // Assume TimezoneInfo object, try accessing 'id'
        try {
          timeZoneName = localTimezone.id;
        } catch (_) {
          // Fallback for TimezoneInfo(Asia/Jakarta, ...) string format if no .id
          final str = localTimezone.toString();
          if (str.startsWith('TimezoneInfo(')) {
            timeZoneName = str.split(',')[0].substring(13);
          } else {
            timeZoneName = 'UTC';
          }
        }
      }
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      print('Error setting local timezone: $e');
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // iOS Settings
    const ios = DarwinInitializationSettings();

    // Android Settings
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: android, iOS: ios);

    await _localNotification.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        // Handle local notification tap
        print('Local Notification Tapped: ${details.payload}');
      },
    );
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'channel_notification',
      'High Importance Notification',
      channelDescription: 'Used For Notification',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
    );

    const iOSPlatformChannelSpecifics = DarwinNotificationDetails();

    const platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotification.show(
      DateTime.now().millisecond, // Unique ID for each notification
      title,
      body,
      platformChannelSpecifics,
      payload: 'plain notification',
    );

    // Save to notification history
    try {
      final controller = Get.find<NotificationController>();
      controller.saveNotification(
        id: const Uuid().v4(),
        title: title,
        body: body,
        data: {},
        timestamp: DateTime.now(),
        isRead: false,
        type: 'local',
      );
    } catch (e) {
      print('Failed to save notification to history: $e');
    }
  }

  Future<void> showProgressNotification() async {
    const maxProgress = 5;
    for (var i = 0; i <= maxProgress; i++) {
      await Future.delayed(const Duration(seconds: 1), () async {
        final androidPlatformChannelSpecifics = AndroidNotificationDetails(
          'progress_channel',
          'Progress Notification',
          channelDescription: 'Channel for progress notifications',
          channelShowBadge: false,
          importance: Importance.max,
          priority: Priority.high,
          onlyAlertOnce: true,
          showProgress: true,
          maxProgress: maxProgress,
          progress: i,
        );

        final platformChannelSpecifics = NotificationDetails(
          android: androidPlatformChannelSpecifics,
        );

        await _localNotification.show(
          1,
          'Progress Notification',
          'Download in progress...',
          platformChannelSpecifics,
        );
      });
    }

    // Save to notification history when completed
    try {
      final controller = Get.find<NotificationController>();
      controller.saveNotification(
        id: const Uuid().v4(),
        title: 'Progress Notification',
        body: 'Download completed',
        data: {},
        timestamp: DateTime.now(),
        isRead: false,
        type: 'local',
      );
    } catch (e) {
      print('Failed to save notification to history: $e');
    }
  }

  Future<void> showCustomSoundNotification() async {
    const androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'custom_sound_channel',
      'Custom Sound Notification',
      channelDescription: 'Notifications with custom sound',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      sound: RawResourceAndroidNotificationSound('md'),
      playSound: true,
    );

    const iOSPlatformChannelSpecifics = DarwinNotificationDetails(
      sound: 'md.mp3',
    );

    const platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotification.show(
      DateTime.now().millisecond,
      'Custom Sound Notification',
      'This is a notification with a custom sound!',
      platformChannelSpecifics,
      payload: 'custom_sound',
    );

    // Save to notification history
    try {
      final controller = Get.find<NotificationController>();
      controller.saveNotification(
        id: const Uuid().v4(),
        title: 'Custom Sound Notification',
        body: 'This is a notification with a custom sound!',
        data: {},
        timestamp: DateTime.now(),
        isRead: false,
        type: 'local',
      );
    } catch (e) {
      print('Failed to save notification to history: $e');
    }
  }
}