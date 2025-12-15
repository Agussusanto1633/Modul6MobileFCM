import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import '../models/notification_model.dart';

class NotificationStorage {
  static const String _notificationsKey = 'notifications';
  static const int _maxNotifications = 100; // Limit to 100 notifications

  // Save all notifications
  static Future<void> saveNotifications(List<NotificationModel> notifications) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Limit to max notifications
      final limitedNotifications = notifications.length > _maxNotifications
          ? notifications.sublist(0, _maxNotifications)
          : notifications;

      final List<Map<String, dynamic>> notificationsJson =
          limitedNotifications.map((n) => n.toJson()).toList();

      await prefs.setString(_notificationsKey, jsonEncode(notificationsJson));
      print('Saved ${limitedNotifications.length} notifications to storage');
    } catch (e) {
      print('Error saving notifications: $e');
    }
  }

  // Get all notifications
  static Future<List<NotificationModel>> getNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getString(_notificationsKey);

      if (notificationsJson == null) return [];

      final List<dynamic> decoded = jsonDecode(notificationsJson);
      final List<NotificationModel> notifications = decoded
          .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Sort by timestamp (newest first)
      notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return notifications;
    } catch (e) {
      print('Error loading notifications: $e');
      return [];
    }
  }

  // Save single notification
  static Future<void> saveNotification(NotificationModel notification) async {
    try {
      final notifications = await getNotifications();

      // Check if notification already exists (by id)
      final existingIndex = notifications.indexWhere((n) => n.id == notification.id);

      if (existingIndex != -1) {
        // Update existing notification
        notifications[existingIndex] = notification;
      } else {
        // Add new notification at the beginning
        notifications.insert(0, notification);
      }

      await saveNotifications(notifications);
      print('Notification saved: ${notification.title}');
    } catch (e) {
      print('Error saving single notification: $e');
    }
  }

  // Mark notification as read
  static Future<void> markAsRead(String notificationId) async {
    try {
      final notifications = await getNotifications();
      final updatedNotifications = notifications.map((notification) {
        if (notification.id == notificationId) {
          return notification.copyWith(isRead: true);
        }
        return notification;
      }).toList();

      await saveNotifications(updatedNotifications);
      print('Notification marked as read: $notificationId');
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  static Future<void> markAllAsRead() async {
    try {
      final notifications = await getNotifications();
      final updatedNotifications = notifications
          .map((notification) => notification.copyWith(isRead: true))
          .toList();

      await saveNotifications(updatedNotifications);
      print('All notifications marked as read');
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  // Delete notification
  static Future<void> deleteNotification(String notificationId) async {
    try {
      final notifications = await getNotifications();
      notifications.removeWhere((notification) => notification.id == notificationId);
      await saveNotifications(notifications);
      print('Notification deleted: $notificationId');
    } catch (e) {
      print('Error deleting notification: $e');
    }
  }

  // Clear all notifications
  static Future<void> clearAllNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_notificationsKey);
      print('All notifications cleared');
    } catch (e) {
      print('Error clearing notifications: $e');
    }
  }

  // Get unread notifications count
  static Future<int> getUnreadCount() async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => !n.isRead).length;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  // Get notifications by type
  static Future<List<NotificationModel>> getNotificationsByType(String type) async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => n.type == type).toList();
    } catch (e) {
      print('Error getting notifications by type: $e');
      return [];
    }
  }

  // Get notifications from last N days
  static Future<List<NotificationModel>> getNotificationsFromLastDays(int days) async {
    try {
      final notifications = await getNotifications();
      final cutoffDate = DateTime.now().subtract(Duration(days: days));

      return notifications
          .where((n) => n.timestamp.isAfter(cutoffDate))
          .toList();
    } catch (e) {
      print('Error getting notifications from last days: $e');
      return [];
    }
  }

  // Get unread notifications
  static Future<List<NotificationModel>> getUnreadNotifications() async {
    try {
      final notifications = await getNotifications();
      return notifications.where((n) => !n.isRead).toList();
    } catch (e) {
      print('Error getting unread notifications: $e');
      return [];
    }
  }

  // Check if storage has notifications
  static Future<bool> hasNotifications() async {
    try {
      final notifications = await getNotifications();
      return notifications.isNotEmpty;
    } catch (e) {
      print('Error checking if has notifications: $e');
      return false;
    }
  }

  // Get notifications summary stats
  static Future<Map<String, int>> getNotificationStats() async {
    try {
      final notifications = await getNotifications();
      final Map<String, int> stats = {
        'total': notifications.length,
        'unread': notifications.where((n) => !n.isRead).length,
        'order': notifications.where((n) => n.type == 'order').length,
        'promo': notifications.where((n) => n.type == 'promo').length,
        'system': notifications.where((n) => n.type == 'system').length,
        'general': notifications.where((n) => n.type == 'general').length,
      };

      return stats;
    } catch (e) {
      print('Error getting notification stats: $e');
      return {
        'total': 0,
        'unread': 0,
        'order': 0,
        'promo': 0,
        'system': 0,
        'general': 0,
      };
    }
  }
}