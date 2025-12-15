import 'package:get/get.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final bool isRead;
  final String type; // 'order', 'promo', 'general', 'system'

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.timestamp,
    required this.isRead,
    required this.type,
  });

  // Factory constructor from JSON
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      data: Map<String, dynamic>.from(json['data'] as Map),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['is_read'] as bool,
      type: json['type'] as String,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
      'type': type,
    };
  }

  // Create a copy with updated values
  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    DateTime? timestamp,
    bool? isRead,
    String? type,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
    );
  }

  // Get formatted time string
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    } else {
      return '${timestamp.day}-${timestamp.month}-${timestamp.year}';
    }
  }

  // Get icon based on type
  String get icon {
    switch (type) {
      case 'order':
        return '📦';
      case 'promo':
        return '🎉';
      case 'system':
        return '⚙️';
      default:
        return '📱';
    }
  }

  // Get color based on type and read status
  String get typeColor {
    if (!isRead) {
      switch (type) {
        case 'order':
          return '#4A90E2'; // Blue for orders
        case 'promo':
          return '#F39C12'; // Orange for promos
        case 'system':
          return '#E74C3C'; // Red for system
        default:
          return '#95A5A6'; // Gray for general
      }
    }
    return '#95A5A6'; // Gray for read
  }

  // Check if notification has navigation data
  bool get hasNavigation {
    return data.containsKey('screen') ||
           data.containsKey('order_id') ||
           data.containsKey('promo_id');
  }

  // Get navigation route
  String? get navigationRoute {
    return data['screen'] as String?;
  }

  // Get navigation arguments
  dynamic get navigationArguments {
    if (data.containsKey('order_id')) return data['order_id'];
    if (data.containsKey('promo_id')) return data['promo_id'];
    return null;
  }
}

// Extension for GetX reactive operations
extension NotificationModelExtensions on NotificationModel {
  Rx<NotificationModel> get obs => Rx<NotificationModel>(this);
}