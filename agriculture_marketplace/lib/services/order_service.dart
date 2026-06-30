import 'package:flutter/foundation.dart';
import 'supabase_service.dart';
import '../models/order_model.dart';

/// Order service for managing customer orders
class OrderService {
  // Use lazy initialization to avoid accessing client before Supabase is initialized
  dynamic get _supabase =>
      SupabaseService.isInitialized ? SupabaseService.client : null;

  /// Create a new order from cart items
  Future<OrderModel> createOrder({
    required List<Map<String, dynamic>> items,
    required double total,
    String currency = 'usd',
  }) async {
    if (_supabase == null) {
      throw Exception('Supabase not initialized');
    }

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception(
          'User not authenticated. Please log in to place an order.',
        );
      }

      if (items.isEmpty) {
        throw Exception('Cannot create an order with no items');
      }

      // Create order
      final orderData = {
        'user_id': user.id,
        'status': 'pending',
        'total': total,
        'currency': currency,
      };

      debugPrint('Creating order with data: $orderData');

      final order = await _supabase
          .from('orders')
          .insert(orderData)
          .select()
          .single();

      final orderId = order['id'] as String?;
      if (orderId == null || orderId.isEmpty) {
        throw Exception('Failed to create order - no order ID returned');
      }

      // Create order items
      final orderItems = <Map<String, dynamic>>[];
      for (final item in items) {
        final orderItem = {
          'order_id': orderId,
          'product_id': item['product_id'] ?? item['id'],
          'title': item['title']?.toString() ?? 'Unknown Item',
          'price': (item['price'] as num?)?.toDouble() ?? 0.0,
          'quantity': (item['quantity'] as num?)?.toInt() ?? 1,
          'metadata': item['metadata'] ?? {},
        };
        orderItems.add(orderItem);
      }

      if (orderItems.isNotEmpty) {
        await _supabase.from('order_items').insert(orderItems);
      }

      // Get full order with items
      final fullOrder = await getOrderById(orderId);
      if (fullOrder == null) {
        // Return basic order if we can't fetch the full one
        return OrderModel.fromJson(order);
      }
      return fullOrder;
    } catch (e) {
      debugPrint('OrderService.createOrder error: $e');
      if (e.toString().contains('violates foreign key constraint')) {
        throw Exception('One or more products are no longer available');
      }
      if (e.toString().contains('not authenticated') ||
          e.toString().contains('JWT')) {
        throw Exception('Your session has expired. Please log in again.');
      }
      throw Exception(
        'Failed to create order: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  /// Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    if (_supabase == null) return null;
    if (orderId.isEmpty) return null;

    try {
      final order = await _supabase
          .from('orders')
          .select('*, order_items(*)')
          .eq('id', orderId)
          .maybeSingle();

      if (order == null) return null;
      return OrderModel.fromJson(order);
    } catch (e) {
      debugPrint('OrderService.getOrderById error: $e');
      return null;
    }
  }

  /// Get all orders for current user
  Future<List<OrderModel>> getUserOrders() async {
    if (_supabase == null) return [];
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final orders = await _supabase
          .from('orders')
          .select('*, order_items(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (orders == null) return [];
      return (orders as List)
          .map((json) {
            try {
              return OrderModel.fromJson(json);
            } catch (e) {
              debugPrint('Error parsing order: $e');
              // Return a minimal order if parsing fails
              return OrderModel(
                id: json['id']?.toString() ?? '',
                userId: json['user_id']?.toString() ?? '',
                status: json['status']?.toString() ?? 'unknown',
                total: (json['total'] as num?)?.toDouble() ?? 0.0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
            }
          })
          .where((o) => o.id.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('OrderService.getUserOrders error: $e');
      return [];
    }
  }

  /// Get all orders (for farmers to see orders of their products)
  /// This queries through order_items joined with products to find orders
  /// containing the farmer's products
  Future<List<OrderModel>> getAllOrders() async {
    if (_supabase == null) return [];
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        debugPrint('getAllOrders: No authenticated user');
        return [];
      }

      debugPrint('getAllOrders: Fetching orders for farmer ${user.id}');

      // First, get all products owned by this farmer
      final products = await _supabase
          .from('products')
          .select('id')
          .eq('farmer_id', user.id);

      final productList = products as List?;
      if (productList == null || productList.isEmpty) {
        debugPrint('getAllOrders: Farmer has no products');
        return [];
      }

      final productIds = productList.map((p) => p['id'] as String).toList();
      debugPrint('getAllOrders: Farmer owns ${productIds.length} products');

      // Get order_items that contain the farmer's products
      final orderItems = await _supabase
          .from('order_items')
          .select('order_id')
          .inFilter('product_id', productIds);

      final orderItemsList = orderItems as List?;
      if (orderItemsList == null || orderItemsList.isEmpty) {
        debugPrint('getAllOrders: No order items found for farmer products');
        return [];
      }

      // Get unique order IDs
      final orderIds = orderItemsList
          .map((item) => item['order_id'] as String)
          .toSet()
          .toList();
      debugPrint(
        'getAllOrders: Found ${orderIds.length} orders with farmer products',
      );

      // Fetch the full orders with items
      final orders = await _supabase
          .from('orders')
          .select('*, order_items(*)')
          .inFilter('id', orderIds)
          .order('created_at', ascending: false);

      final ordersList = orders as List?;
      debugPrint('getAllOrders: Fetched ${ordersList?.length ?? 0} orders');

      if (ordersList == null) return [];
      return ordersList
          .map((json) {
            try {
              return OrderModel.fromJson(json);
            } catch (e) {
              debugPrint('Error parsing order: $e');
              return OrderModel(
                id: json['id']?.toString() ?? '',
                userId: json['user_id']?.toString() ?? '',
                status: json['status']?.toString() ?? 'unknown',
                total: (json['total'] as num?)?.toDouble() ?? 0.0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
            }
          })
          .where((o) => o.id.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('OrderService.getAllOrders error: $e');
      return [];
    }
  }

  /// Update order status
  Future<OrderModel> updateOrderStatus(
    String orderId,
    String status, {
    String? paymentId,
  }) async {
    if (_supabase == null) {
      throw Exception('Supabase not initialized');
    }

    if (orderId.isEmpty) {
      throw Exception('Order ID is required');
    }

    try {
      final updates = <String, dynamic>{'status': status};

      if (paymentId != null && paymentId.isNotEmpty) {
        updates['payment_id'] = paymentId;
      }

      if (status.toLowerCase() == 'paid') {
        updates['paid_at'] = DateTime.now().toIso8601String();
      }

      final order = await _supabase
          .from('orders')
          .update(updates)
          .eq('id', orderId)
          .select('*, order_items(*)')
          .maybeSingle();

      if (order == null) {
        throw Exception(
          'Order not found or you do not have permission to update it',
        );
      }

      return OrderModel.fromJson(order);
    } catch (e) {
      debugPrint('OrderService.updateOrderStatus error: $e');
      if (e.toString().contains('not found') ||
          e.toString().contains('permission')) {
        rethrow;
      }
      throw Exception(
        'Failed to update order: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  /// Cancel an order
  Future<void> cancelOrder(String orderId) async {
    if (orderId.isEmpty) {
      throw Exception('Order ID is required');
    }

    try {
      // First check if the order exists and can be cancelled
      final existingOrder = await getOrderById(orderId);
      if (existingOrder == null) {
        throw Exception('Order not found');
      }

      final status = existingOrder.status.toLowerCase();
      if (status == 'delivered' || status == 'shipped') {
        throw Exception(
          'Cannot cancel an order that has been shipped or delivered',
        );
      }
      if (status == 'cancelled') {
        throw Exception('Order is already cancelled');
      }

      await updateOrderStatus(orderId, 'cancelled');
    } catch (e) {
      debugPrint('OrderService.cancelOrder error: $e');
      if (e.toString().contains('Cannot cancel') ||
          e.toString().contains('already cancelled') ||
          e.toString().contains('not found')) {
        rethrow;
      }
      throw Exception(
        'Failed to cancel order: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
}
