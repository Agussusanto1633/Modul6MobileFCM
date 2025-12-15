import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';
import '../models/service_model.dart';
import 'auth_controller.dart';

// ============================================
// ORDER CONTROLLER - MANAGE SERVICE ORDERS
// ============================================
class OrderController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Reactive variables
  var orders = <OrderModel>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  // ========================================
  // FETCH ALL ORDERS
  // ========================================
  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('📦 Fetching orders from Supabase...');

      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.id;

      if (userId == null) {
        print('❌ No user logged in');
        return;
      }

      final response = await _supabase
          .from('orders')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      print('📋 Orders data: $response');

      if (response != null) {
        List<OrderModel> fetchedOrders = [];

        for (var item in response) {
          try {
            fetchedOrders.add(OrderModel.fromJson(item));
          } catch (e) {
            print('❌ Error parsing order: $e');
            print('❌ Problematic data: $item');
          }
        }

        orders.value = fetchedOrders;
        print('✅ Successfully fetched ${orders.length} orders');
      } else {
        print('⚠️ No orders found');
        orders.value = [];
      }

    } catch (e, stackTrace) {
      print('❌ Error fetching orders: $e');
      print('❌ Stack trace: $stackTrace');
      errorMessage.value = 'Gagal memuat pesanan: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  // ========================================
  // CREATE NEW ORDER
  // ========================================
  Future<bool> createOrder({
    required ServiceModel service,
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    required String orderDateTime,
    required bool isUrgent,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('🛒 Creating new order...');
      print('📋 Service: ${service.name}');
      print('👤 Customer: $customerName');
      print('📱 Phone: $customerPhone');
      print('📍 Address: $customerAddress');
      print('⏰ DateTime: $orderDateTime');
      print('🚨 Urgent: $isUrgent');
      print('💳 Payment: $paymentMethod');

      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.id;

      if (userId == null) {
        errorMessage.value = 'User tidak terautentikasi';
        return false;
      }

      final orderData = {
        'service_id': service.id,
        'service_name': service.name,
        'service_description': service.description,
        'service_price': service.price,
        'service_icon': service.icon,
        'service_color': service.colorHex ?? '#2196F3',
        'service_image_url': service.imageUrl,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'customer_address': customerAddress,
        'order_datetime': orderDateTime,
        'is_urgent': isUrgent,
        'payment_method': paymentMethod,
        'status': 'pending', // Default status
        'notes': notes,
        'user_id': userId,
      };

      print('📤 Sending order data: $orderData');

      final response = await _supabase
          .from('orders')
          .insert(orderData)
          .select()
          .single();

      print('📥 Order created: $response');

      if (response != null) {
        final newOrder = OrderModel.fromJson(response);
        orders.insert(0, newOrder); // Add to beginning of list
        print('✅ Order created successfully');

        // Show success message
        Get.snackbar(
          '✅ Pesanan Berhasil!',
          'Pesanan Anda telah dibuat dengan ID: ${newOrder.id}',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
          duration: const Duration(seconds: 3),
          snackPosition: SnackPosition.TOP,
        );

        return true;
      } else {
        errorMessage.value = 'Gagal membuat pesanan: Response null';
        print('❌ Failed to create order: Response null');
        return false;
      }

    } catch (e, stackTrace) {
      print('❌ Error creating order: $e');
      print('❌ Stack trace: $stackTrace');
      errorMessage.value = 'Gagal membuat pesanan: ${e.toString()}';

      // Show error message
      Get.snackbar(
        '❌ Gagal Membuat Pesanan',
        errorMessage.value,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
        duration: const Duration(seconds: 3),
        snackPosition: SnackPosition.TOP,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ========================================
  // UPDATE ORDER STATUS
  // ========================================
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('🔄 Updating order status: $orderId -> $newStatus');

      final response = await _supabase
          .from('orders')
          .update({
            'status': newStatus,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId)
          .select()
          .single();

      if (response != null) {
        // Update local list
        final index = orders.indexWhere((order) => order.id == orderId);
        if (index != -1) {
          orders[index] = orders[index].copyWith(
            status: newStatus,
            updatedAt: DateTime.now(),
          );
          orders.refresh();
        }

        print('✅ Order status updated successfully');
        return true;
      } else {
        errorMessage.value = 'Gagal mengupdate status pesanan';
        return false;
      }

    } catch (e, stackTrace) {
      print('❌ Error updating order status: $e');
      print('❌ Stack trace: $stackTrace');
      errorMessage.value = 'Gagal mengupdate status: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ========================================
  // CANCEL ORDER
  // ========================================
  Future<bool> cancelOrder(String orderId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('❌ Cancelling order: $orderId');

      final response = await _supabase
          .from('orders')
          .update({
            'status': 'cancelled',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId)
          .select()
          .single();

      if (response != null) {
        // Update local list
        final index = orders.indexWhere((order) => order.id == orderId);
        if (index != -1) {
          orders[index] = orders[index].copyWith(
            status: 'cancelled',
            updatedAt: DateTime.now(),
          );
          orders.refresh();
        }

        print('✅ Order cancelled successfully');

        Get.snackbar(
          '✅ Pesanan Dibatalkan',
          'Pesanan Anda telah berhasil dibatalkan',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          icon: const Icon(Icons.cancel, color: Colors.white),
          duration: const Duration(seconds: 2),
        );

        return true;
      } else {
        errorMessage.value = 'Gagal membatalkan pesanan';
        return false;
      }

    } catch (e, stackTrace) {
      print('❌ Error cancelling order: $e');
      print('❌ Stack trace: $stackTrace');
      errorMessage.value = 'Gagal membatalkan: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ========================================
  // DELETE ORDER
  // ========================================
  Future<bool> deleteOrder(String orderId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      print('🗑️ Deleting order: $orderId');

      final response = await _supabase
          .from('orders')
          .delete()
          .eq('id', orderId);

      if (response != null) {
        // Remove from local list
        orders.removeWhere((order) => order.id == orderId);
        orders.refresh();

        print('✅ Order deleted successfully');

        Get.snackbar(
          '✅ Pesanan Dihapus',
          'Pesanan Anda telah berhasil dihapus',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          icon: const Icon(Icons.delete, color: Colors.white),
          duration: const Duration(seconds: 2),
        );

        return true;
      } else {
        errorMessage.value = 'Gagal menghapus pesanan';
        return false;
      }

    } catch (e, stackTrace) {
      print('❌ Error deleting order: $e');
      print('❌ Stack trace: $stackTrace');
      errorMessage.value = 'Gagal menghapus: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ========================================
  // GET ORDERS BY STATUS
  // ========================================
  List<OrderModel> getOrdersByStatus(String status) {
    return orders.where((order) => order.status == status).toList();
  }

  // ========================================
  // GET PENDING ORDERS
  // ========================================
  List<OrderModel> get pendingOrders {
    return getOrdersByStatus('pending');
  }

  // ========================================
  // GET ACTIVE ORDERS (not completed or cancelled)
  // ========================================
  List<OrderModel> get activeOrders {
    return orders.where((order) =>
        order.status != 'completed' && order.status != 'cancelled').toList();
  }

  // ========================================
  // GET COMPLETED ORDERS
  // ========================================
  List<OrderModel> get completedOrders {
    return getOrdersByStatus('completed');
  }

  // ========================================
  // REFRESH ORDERS
  // ========================================
  Future<void> refresh() async {
    await fetchOrders();
  }
}