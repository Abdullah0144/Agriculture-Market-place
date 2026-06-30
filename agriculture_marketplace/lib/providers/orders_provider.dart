import 'package:flutter/foundation.dart';
import '../services/order_service.dart';
import '../services/supabase_service.dart';
import '../models/order_model.dart';

class OrdersProvider extends ChangeNotifier {
  final _orderService = OrderService();
  List<OrderModel> _orders = [];
  bool _loading = false;
  bool _initialized = false;
  String? _errorMessage;

  bool get loading => _loading;
  bool get initialized => _initialized;
  List<OrderModel> get orders => List.unmodifiable(_orders);
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  /// Get a single order by ID (returns null if not found)
  OrderModel? getOrderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get orders filtered by status
  List<OrderModel> getOrdersByStatus(String status) {
    return _orders
        .where((o) => o.status.toLowerCase() == status.toLowerCase())
        .toList();
  }

  /// Get pending orders count
  int get pendingOrdersCount => _orders
      .where(
        (o) =>
            o.status.toLowerCase() == 'pending' ||
            o.status.toLowerCase() == 'awaiting_payment',
      )
      .length;

  // Track if we're loading as farmer (to fetch all orders via RLS)
  bool _isFarmer = false;

  OrdersProvider() {
    // Don't auto-load here - wait for setUserRole to be called
    // This ensures we load the correct orders for the user's role
    _initialized = true;
  }

  /// Clear any error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Set whether to load orders as a farmer (all orders with their products)
  /// or as a customer (only their own orders)
  void setUserRole(String role) {
    debugPrint(
      'OrdersProvider.setUserRole: role=$role, current _isFarmer=$_isFarmer, orders.length=${_orders.length}',
    );
    final newIsFarmer = role.toLowerCase() == 'farmer';
    final roleChanged = _isFarmer != newIsFarmer;
    _isFarmer = newIsFarmer;

    // Always reload when role is set (handles initial load case)
    // This ensures orders are loaded correctly even on first login
    if (roleChanged || _orders.isEmpty) {
      debugPrint(
        'OrdersProvider.setUserRole: Triggering refresh (roleChanged=$roleChanged, ordersEmpty=${_orders.isEmpty})',
      );
      refresh();
    }
  }

  Future<void> _load() async {
    if (!SupabaseService.isInitialized) {
      debugPrint('OrdersProvider._load: Supabase not initialized');
      _initialized = true;
      notifyListeners();
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Farmers see all orders (filtered by RLS to their products)
      // Customers see only their own orders
      debugPrint('OrdersProvider._load: isFarmer=$_isFarmer');
      if (_isFarmer) {
        debugPrint('OrdersProvider._load: Calling getAllOrders() for farmer');
        _orders = await _orderService.getAllOrders();
      } else {
        debugPrint(
          'OrdersProvider._load: Calling getUserOrders() for customer',
        );
        _orders = await _orderService.getUserOrders();
      }
      debugPrint('OrdersProvider._load: Loaded ${_orders.length} orders');
      _initialized = true;
    } catch (e) {
      debugPrint('OrdersProvider._load error: $e');
      _errorMessage = 'Failed to load orders. Please try again.';
      _initialized = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<OrderModel> createOrder({
    required List<Map<String, dynamic>> items,
    required double total,
    String currency = 'usd',
  }) async {
    // Validate inputs
    if (items.isEmpty) {
      throw Exception('Cannot create an order with no items');
    }
    if (total < 0) {
      throw Exception('Order total cannot be negative');
    }

    // Demo mode: create local mock order when Supabase is not initialized
    if (!SupabaseService.isInitialized) {
      final now = DateTime.now();
      final mockOrderId = 'demo_${now.millisecondsSinceEpoch}';

      final orderItems = items.asMap().entries.map((entry) {
        return OrderItem(
          id: '${mockOrderId}_item_${entry.key}',
          orderId: mockOrderId,
          productId:
              entry.value['product_id']?.toString() ??
              entry.value['id']?.toString(),
          title: entry.value['title']?.toString() ?? 'Item',
          price: (entry.value['price'] as num?)?.toDouble() ?? 0.0,
          quantity: (entry.value['quantity'] as num?)?.toInt() ?? 1,
        );
      }).toList();

      final mockOrder = OrderModel(
        id: mockOrderId,
        userId: 'demo_user',
        status: 'pending',
        total: total,
        currency: currency,
        createdAt: now,
        updatedAt: now,
        items: orderItems,
      );

      _orders.insert(0, mockOrder);
      notifyListeners();
      return mockOrder;
    }

    // Prevent concurrent order creation
    if (_loading) {
      throw Exception('Please wait, another operation is in progress');
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final order = await _orderService.createOrder(
        items: items,
        total: total,
        currency: currency,
      );
      await _load(); // Refresh orders list
      return order;
    } catch (e) {
      _errorMessage =
          'Failed to create order: ${e.toString().replaceAll('Exception: ', '')}';
      notifyListeners();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Backwards-compatible API used by some tests and older code.
  /// Accepts a map-like order payload and returns the created order id.
  Future<String> addOrder(Map<String, dynamic> payload) async {
    // Build items list expected by service
    final items =
        (payload['items'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        [
          {
            'title': payload['cropName'] ?? payload['title'] ?? 'Item',
            'price': payload['price'] ?? 0.0,
            'quantity': payload['quantity'] ?? 1,
          },
        ];

    final order = await createOrder(
      items: items,
      total:
          (payload['price'] as num?)?.toDouble() ??
          (payload['total'] as num?)?.toDouble() ??
          0.0,
      currency: payload['currency'] ?? 'usd',
    );
    return order.id;
  }

  Future<void> updateOrderStatus(
    String id,
    String status, {
    String? paymentId,
  }) async {
    // Validate inputs
    if (id.isEmpty) {
      throw Exception('Order ID is required');
    }
    final validStatuses = [
      'pending',
      'awaiting_payment',
      'paid',
      'cancelled',
      'processing',
      'shipped',
      'delivered',
    ];
    if (!validStatuses.contains(status.toLowerCase())) {
      debugPrint('Warning: Unknown status "$status" - proceeding anyway');
    }

    if (!SupabaseService.isInitialized) {
      // Update locally in demo mode
      final index = _orders.indexWhere((o) => o.id == id);
      if (index == -1) {
        throw Exception('Order not found');
      }
      final oldOrder = _orders[index];
      final now = DateTime.now();
      // Create updated order locally without calling service
      final updatedOrder = OrderModel(
        id: oldOrder.id,
        userId: oldOrder.userId,
        status: status,
        total: oldOrder.total,
        currency: oldOrder.currency,
        paymentId: paymentId ?? oldOrder.paymentId,
        createdAt: oldOrder.createdAt,
        updatedAt: now,
        paidAt: status == 'paid' ? now : oldOrder.paidAt,
        items: oldOrder.items,
      );
      _orders[index] = updatedOrder;
      notifyListeners();
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.updateOrderStatus(id, status, paymentId: paymentId);
      await _load(); // Refresh orders list
    } catch (e) {
      _errorMessage =
          'Failed to update order: ${e.toString().replaceAll('Exception: ', '')}';
      notifyListeners();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> cancelOrder(String id) async {
    if (id.isEmpty) {
      throw Exception('Order ID is required');
    }

    // Check if order exists and can be cancelled
    final order = getOrderById(id);
    if (order != null) {
      final status = order.status.toLowerCase();
      if (status == 'delivered' || status == 'shipped') {
        throw Exception(
          'Cannot cancel an order that has been shipped or delivered',
        );
      }
      if (status == 'cancelled') {
        throw Exception('Order is already cancelled');
      }
    }

    if (!SupabaseService.isInitialized) {
      // Demo mode: cancel locally
      await updateOrderStatus(id, 'cancelled');
      return;
    }

    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _orderService.cancelOrder(id);
      await _load(); // Refresh orders list
    } catch (e) {
      _errorMessage =
          'Failed to cancel order: ${e.toString().replaceAll('Exception: ', '')}';
      notifyListeners();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Fetch a specific order by ID from the server
  Future<OrderModel?> fetchOrderById(String id) async {
    if (id.isEmpty) return null;

    if (!SupabaseService.isInitialized) {
      return getOrderById(id);
    }

    try {
      return await _orderService.getOrderById(id);
    } catch (e) {
      debugPrint('OrdersProvider.fetchOrderById error: $e');
      return null;
    }
  }

  Future<void> refresh() async {
    await _load();
  }
}
