import 'package:flutter/material.dart';

// ============================================
// ORDER MODEL - FOR MANAGING SERVICE ORDERS
// ============================================
class OrderModel {
  final String id;
  final String serviceId;
  final String serviceName;
  final String serviceDescription;
  final String servicePrice;
  final String serviceIcon;
  final String serviceColor;
  final String? serviceImageUrl;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String orderDateTime;
  final String? orderDateTimeISO;
  final bool isUrgent;
  final String paymentMethod;
  final String status; // pending, confirmed, in_progress, completed, cancelled
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? userId; // User ID dari auth

  OrderModel({
    required this.id,
    required this.serviceId,
    required this.serviceName,
    required this.serviceDescription,
    required this.servicePrice,
    required this.serviceIcon,
    required this.serviceColor,
    this.serviceImageUrl,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.orderDateTime,
    this.orderDateTimeISO,
    required this.isUrgent,
    required this.paymentMethod,
    this.status = 'pending',
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.userId,
  });

  // ========================================
  // FROM JSON (Supabase)
  // ========================================
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? '',
      serviceId: json['service_id']?.toString() ?? '',
      serviceName: json['service_name']?.toString() ?? '',
      serviceDescription: json['service_description']?.toString() ?? '',
      servicePrice: json['service_price']?.toString() ?? '',
      serviceIcon: json['service_icon']?.toString() ?? 'build',
      serviceColor: json['service_color']?.toString() ?? '#2196F3',
      serviceImageUrl: json['service_image_url']?.toString(),
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      customerAddress: json['customer_address']?.toString() ?? '',
      orderDateTime: json['order_datetime']?.toString() ?? '',
      orderDateTimeISO: json['order_datetime_iso']?.toString(),
      isUrgent: json['is_urgent'] ?? false,
      paymentMethod: json['payment_method']?.toString() ?? 'cash',
      status: json['status']?.toString() ?? 'pending',
      notes: json['notes']?.toString(),
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
      userId: json['user_id']?.toString(),
    );
  }

  // ========================================
  // TO JSON (Supabase)
  // ========================================
  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'service_name': serviceName,
      'service_description': serviceDescription,
      'service_price': servicePrice,
      'service_icon': serviceIcon,
      'service_color': serviceColor,
      'service_image_url': serviceImageUrl,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_address': customerAddress,
      'order_datetime': orderDateTime,
      'is_urgent': isUrgent,
      'payment_method': paymentMethod,
      'status': status,
      'notes': notes,
      'user_id': userId,
      // created_at and updated_at will be handled by database
    };
  }

  // ========================================
  // COPY WITH
  // ========================================
  OrderModel copyWith({
    String? id,
    String? serviceId,
    String? serviceName,
    String? serviceDescription,
    String? servicePrice,
    String? serviceIcon,
    String? serviceColor,
    String? serviceImageUrl,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? orderDateTime,
    bool? isUrgent,
    String? paymentMethod,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
  }) {
    return OrderModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      servicePrice: servicePrice ?? this.servicePrice,
      serviceIcon: serviceIcon ?? this.serviceIcon,
      serviceColor: serviceColor ?? this.serviceColor,
      serviceImageUrl: serviceImageUrl ?? this.serviceImageUrl,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      orderDateTime: orderDateTime ?? this.orderDateTime,
      isUrgent: isUrgent ?? this.isUrgent,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }

  // ========================================
  // GET COLOR (Material Color)
  // ========================================
  Color getServiceColor() {
    try {
      final hex = serviceColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (e) {
      return Colors.blue;
    }
  }

  // ========================================
  // GET ICON (Material Icon)
  // ========================================
  IconData getServiceIcon() {
    switch (serviceIcon.toLowerCase()) {
      case 'format_paint':
        return Icons.format_paint;
      case 'sports_motorsports':
        return Icons.sports_motorsports;
      case 'build':
        return Icons.build;
      case 'oil_barrel':
        return Icons.oil_barrel;
      case 'settings_suggest':
        return Icons.settings_suggest;
      case 'trip_origin':
        return Icons.trip_origin;
      case 'water_drop':
        return Icons.water_drop;
      case 'battery_charging_full':
        return Icons.battery_charging_full;
      case 'speed':
        return Icons.speed;
      case 'settings':
        return Icons.settings;
      default:
        return Icons.build;
    }
  }

  // ========================================
  // GET STATUS COLOR
  // ========================================
  Color getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ========================================
  // GET STATUS DISPLAY NAME
  // ========================================
  String getStatusDisplayName() {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'in_progress':
        return 'Sedang Diproses';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Unknown';
    }
  }

  // ========================================
  // CALCULATE TOTAL PRICE
  // ========================================
  String calculateTotalPrice() {
    // Remove "Rp " and convert to number
    final priceText = servicePrice.replaceAll('Rp ', '').replaceAll('.', '');
    try {
      double price = double.parse(priceText);
      if (isUrgent) {
        price *= 1.2; // Add 20% for urgent orders
      }
      return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    } catch (e) {
      return servicePrice;
    }
  }

  // ========================================
  // TO STRING
  // ========================================
  @override
  String toString() {
    return 'OrderModel(id: $id, serviceName: $serviceName, status: $status)';
  }

  // ========================================
  // EQUALITY
  // ========================================
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
