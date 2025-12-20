import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
import '../services/notification_storage.dart';

class NotificationController extends GetxController {
  static NotificationController get to => Get.find();

  // Reactive variables
  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;
  final RxInt _unreadCount = 0.obs;
  final RxBool _isLoading = false.obs;
  final RxString _filter =
      'all'.obs; // 'all', 'unread', 'order', 'promo', 'system', 'general'

  // Getters
  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount.value;
  bool get isLoading => _isLoading.value;
  String get filter => _filter.value;

  // Get filtered notifications
  List<NotificationModel> get filteredNotifications {
    switch (_filter.value) {
      case 'unread':
        return _notifications.where((n) => !n.isRead).toList();
      case 'order':
        return _notifications.where((n) => n.type == 'order').toList();
      case 'promo':
        return _notifications.where((n) => n.type == 'promo').toList();
      case 'system':
        return _notifications.where((n) => n.type == 'system').toList();
      case 'general':
        return _notifications.where((n) => n.type == 'general').toList();
      default:
        return _notifications;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
    // Update unread count periodically
    ever(_notifications, (_) => _updateUnreadCount());
  }

  // Load all notifications from storage
  Future<void> loadNotifications() async {
    try {
      _isLoading.value = true;
      final loadedNotifications = await NotificationStorage.getNotifications();
      _notifications.assignAll(loadedNotifications);
      _updateUnreadCount();
      print('Loaded ${_notifications.length} notifications');
    } catch (e) {
      print('Error loading notifications: $e');
      Get.snackbar(
        'Error',
        'Gagal memuat notifikasi',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  // Save notification to storage
  Future<void> saveNotification({
    required String id,
    required String title,
    required String body,
    required Map<String, dynamic> data,
    required DateTime timestamp,
    required bool isRead,
    required String type,
  }) async {
    try {
      final notification = NotificationModel(
        id: id,
        title: title,
        body: body,
        data: data,
        timestamp: timestamp,
        isRead: isRead,
        type: type,
      );

      // Add to local list
      _notifications.insert(0, notification);

      // Save to storage
      await NotificationStorage.saveNotification(notification);

      // Show snackbar for new notification if app is in foreground
      if (!isRead) {
        Get.snackbar(
          title,
          body,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
          snackPosition: SnackPosition.TOP,
        );
      }

      print('Notification saved: $title');
    } catch (e) {
      print('Error saving notification: $e');
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        await NotificationStorage.markAsRead(notificationId);
        _updateUnreadCount();
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      _notifications.assignAll(
        _notifications.map((n) => n.copyWith(isRead: true)).toList(),
      );
      await NotificationStorage.markAllAsRead();
      _updateUnreadCount();

      Get.snackbar(
        'Sukses',
        'Semua notifikasi ditandai sebagai dibaca',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      _notifications.removeWhere((n) => n.id == notificationId);
      await NotificationStorage.deleteNotification(notificationId);
      _updateUnreadCount();

      Get.snackbar(
        'Sukses',
        'Notifikasi dihapus',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error deleting notification: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      // Show confirmation dialog
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Hapus Semua Notifikasi'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus semua notifikasi?',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Hapus'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        _notifications.clear();
        await NotificationStorage.clearAllNotifications();
        _updateUnreadCount();

        Get.snackbar(
          'Sukses',
          'Semua notifikasi dihapus',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('Error clearing all notifications: $e');
    }
  }

  // Set filter
  void setFilter(String newFilter) {
    _filter.value = newFilter;
  }

  // Navigate based on notification
  void navigateFromNotification(NotificationModel notification) {
    // Mark as read
    markAsRead(notification.id);

    // Navigate if has navigation data
    if (notification.hasNavigation) {
      final route = notification.navigationRoute;
      final args = notification.navigationArguments;

      if (route != null) {
        switch (route) {
          case 'order_detail':
            if (args != null) {
              Get.toNamed('/order', arguments: args);
            }
            break;
          case 'orders':
            Get.toNamed('/orders');
            break;
          case 'promo_detail':
            if (args != null) {
              Get.toNamed('/promo', arguments: args);
            }
            break;
          case 'todos':
            Get.toNamed('/todos');
            break;
          default:
            Get.toNamed('/notifications');
        }
      } else if (args != null) {
        // Default to order detail if order_id exists
        Get.toNamed('/order', arguments: args);
      }
    }
  }

  // Refresh notifications
  @override
  Future<void> refresh() async {
    await loadNotifications();
  }

  // Get notification stats
  Map<String, int> getNotificationStats() {
    final stats = <String, int>{};
    stats['total'] = _notifications.length;
    stats['unread'] = _notifications.where((n) => !n.isRead).length;
    stats['order'] = _notifications.where((n) => n.type == 'order').length;
    stats['promo'] = _notifications.where((n) => n.type == 'promo').length;
    stats['system'] = _notifications.where((n) => n.type == 'system').length;
    stats['general'] = _notifications.where((n) => n.type == 'general').length;
    return stats;
  }

  // Add sample notification for testing
  void addSampleNotification() {
    final sampleNotifications = [
      {
        'title': 'Pesanan Baru',
        'body': 'Anda memiliki pesanan baru dari Budi Santoso',
        'type': 'order',
        'data': {'screen': 'order_detail', 'order_id': 'ORD-001'},
      },
      {
        'title': 'Promo Spesial',
        'body': 'Dapatkan diskon 50% untuk layanan premium',
        'type': 'promo',
        'data': {'screen': 'promo_detail', 'promo_id': 'PROMO-001'},
      },
      {
        'title': 'Sistem',
        'body': 'Pemeliharaan sistem akan dilakukan besok pukul 02:00',
        'type': 'system',
        'data': {'screen': 'notifications'},
      },
    ];

    final sample =
        sampleNotifications[DateTime.now().millisecond %
            sampleNotifications.length];

    saveNotification(
      id: const Uuid().v4(),
      title: sample['title'] as String,
      body: sample['body'] as String,
      data: sample['data'] as Map<String, dynamic>,
      timestamp: DateTime.now(),
      isRead: false,
      type: sample['type'] as String,
    );
  }

  // Update unread count
  void _updateUnreadCount() {
    _unreadCount.value = _notifications.where((n) => !n.isRead).length;
  }

  // Check if has unread notifications
  bool get hasUnreadNotifications => _unreadCount.value > 0;

  // Get recent notifications (last 5)
  List<NotificationModel> get recentNotifications {
    return _notifications.take(5).toList();
  }
}
