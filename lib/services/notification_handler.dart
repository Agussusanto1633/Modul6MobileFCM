import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../controllers/notification_controller.dart';

String _getNotificationType(Map<String, dynamic> data) {
  if (data['type'] != null) return data['type'] as String;
  if (data['screen'] != null) {
    switch (data['screen']) {
      case 'order_detail':
      case 'orders':
        return 'order';

      case 'promo_detail':
        return 'promo';
      case 'todos':
        return 'todo';
      default:
        return 'general';
    }
  }
  return 'general';
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔔 Pesan diterima di background: ${message.notification?.title}');

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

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

  const NotificationDetails platformChannelSpecifics = NotificationDetails(
    android: androidPlatformChannelSpecifics,
  );

  await flutterLocalNotificationsPlugin.show(
    message.notification?.hashCode ?? DateTime.now().millisecond,
    message.notification?.title ?? 'No Title',
    message.notification?.body ?? '',
    platformChannelSpecifics,
    payload: jsonEncode(message.toMap()),
  );

  try {
    final controller = Get.put(NotificationController(), permanent: true);
    controller.saveNotification(
      id: const Uuid().v4(),
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: false,
      type: _getNotificationType(message.data),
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
  final FlutterLocalNotificationsPlugin _localNotification =
      FlutterLocalNotificationsPlugin();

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

    Get.put(NotificationController(), permanent: true);

    final platform =
        _localNotification
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await platform?.createNotificationChannel(_androidChannel);

    try {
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

      print('📋 Izin notifikasi: ${settings.authorizationStatus}');

      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        print('🔑 FCM Token: $token');
      }

      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        print('🎯 App dibuka dari notifikasi (terminated state)');
        _handleNotificationOpened(initialMessage);
      }

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print('🎯 App dibuka dari notifikasi (background state)');
        _handleNotificationOpened(message);
      });

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print(
          '🔔 Pesan diterima di foreground: ${message.notification?.title}',
        );
        _handleForegroundMessage(message);
      });

      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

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

    final controller = Get.find<NotificationController>();
    controller.saveNotification(
      id: const Uuid().v4(),
      title: notification.title ?? 'No Title',
      body: notification.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: false,
      type: _getNotificationType(message.data),
    );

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
          sound: RawResourceAndroidNotificationSound('md'),
          playSound: true,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(message.toMap()),
    );

    Get.snackbar(
      notification.title ?? 'Notifikasi Baru',
      notification.body ?? '',
      backgroundColor: _getNotificationColor(message.data['type']),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      icon: Icon(
        _getNotificationIcon(message.data['type']),
        color: Colors.white,
      ),
      onTap: (snack) {
        _navigateBasedOnNotification(message.data);
      },
    );
  }

  void _handleNotificationOpened(RemoteMessage message) {
    print('🎯 Notifikasi dibuka:');
    print('   Title: ${message.notification?.title}');
    print('   Data: ${message.data}');

    final controller = Get.find<NotificationController>();
    controller.saveNotification(
      id: const Uuid().v4(),
      title: message.notification?.title ?? 'No Title',
      body: message.notification?.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
      isRead: true,
      type: _getNotificationType(message.data),
    );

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
          }
          break;
        case 'notifications':
          print('🔔 Navigating to notifications history');
          Get.toNamed('/notifications');
          break;
        case 'todos':
          print('✅ Navigating to todos list');
          Get.toNamed('/todos');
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

  static Color _getNotificationColor(String? type) {
    switch (type) {
      case 'order':
        return Colors.blue;
      case 'promo':
        return Colors.orange;
      case 'system':
        return Colors.red;
      case 'todo':
        return Colors.green;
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
      case 'todo':
        return Icons.check_circle_outline;
      default:
        return Icons.notifications_outlined;
    }
  }

  Future<String?> getFCMToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Subscribed to topic: $topic');
    } catch (e) {
      print('❌ Error subscribing to topic $topic: $e');
    }
  }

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
      final dynamic localTimezone = await FlutterTimezone.getLocalTimezone();
      String timeZoneName;
      if (localTimezone is String) {
        timeZoneName = localTimezone;
      } else {
        try {
          timeZoneName = localTimezone.id;
        } catch (_) {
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

    const ios = DarwinInitializationSettings();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android, iOS: ios);

    await _localNotification.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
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
      DateTime.now().millisecond,
      title,
      body,
      platformChannelSpecifics,
      payload: 'plain notification',
    );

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
