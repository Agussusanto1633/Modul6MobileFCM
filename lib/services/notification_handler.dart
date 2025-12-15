import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
import '../controllers/notification_controller.dart';

// Top-level function for background message handling
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('🔔 Pesan diterima di background: ${message.notification?.title}');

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

  Future<void> initPushNotification() async {
    print('🚀 Initializing Firebase Push Notifications...');

    // Initialize NotificationController
    Get.put(NotificationController(), permanent: true);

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

    // Show in-app notification (snackbar) since we can't use local notifications
    Get.snackbar(
      notification.title ?? 'Notifikasi Baru',
      notification.body ?? '',
      backgroundColor: NotificationHandler._getNotificationColor(message.data['type']),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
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
}