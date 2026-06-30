import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../services/supabase_service.dart';

class CartProvider extends ChangeNotifier {
  final _dbService = DatabaseService();
  Map<String, Map<String, dynamic>> _items = {};
  bool _loading = false;
  bool _initialized = false;
  StreamSubscription<dynamic>? _authSub;

  bool get loading => _loading;
  bool get initialized => _initialized;
  Map<String, Map<String, dynamic>> get items => Map.unmodifiable(_items);
  int get itemCount => _items.length;

  double get totalAmount {
    double total = 0;
    for (final item in _items.values) {
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final qty = (item['quantity'] as num?)?.toDouble() ?? 1.0;
      total += price * qty;
    }
    return total;
  }

  CartProvider() {
    if (SupabaseService.isInitialized) {
      _load();
    } else {
      // Mark as initialized immediately in demo mode
      _initialized = true;
    }
    // Listen for auth changes (sign-in / sign-out) and refresh cart
    _authSub = SupabaseService.authChanges.listen((_) {
      // reload cart on auth change
      _load();
    });
  }

  Future<void> _load() async {
    if (!SupabaseService.isInitialized) {
      _initialized = true;
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      final cart = await _dbService.getCart();
      _items.clear();

      if (cart != null && cart['cart_items'] != null) {
        final cartItems = cart['cart_items'] as List;
        for (final item in cartItems) {
          final product = item['products'] as Map<String, dynamic>?;
          final itemId = item['id']?.toString() ?? '';
          if (itemId.isNotEmpty) {
            _items[itemId] = {
              'id': itemId,
              'product_id': item['product_id']?.toString() ?? '',
              'title': product?['title'] ?? item['title'] ?? '',
              'price': (item['price'] as num?)?.toDouble() ?? 0.0,
              'quantity': item['quantity'] ?? 1,
              'image_url':
                  product?['image_url'] ??
                  product?['imageUrl'] ??
                  item['image_url'],
            };
          }
        }
      }
      _initialized = true;
    } catch (e) {
      // Handle error silently
      _initialized = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(Map<String, dynamic> product, {int quantity = 1}) async {
    if (!SupabaseService.isInitialized) {
      // Fallback to local storage if Supabase not initialized
      final id =
          product['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString();
      if (_items.containsKey(id)) {
        _items[id]!['quantity'] = (_items[id]!['quantity'] as int) + quantity;
      } else {
        _items[id] = {
          'id': id,
          'product_id': product['id']?.toString() ?? id,
          'title': product['title'] ?? '',
          'price': (product['price'] as num?)?.toDouble() ?? 0.0,
          'quantity': quantity,
          'image_url':
              product['image_url'] ?? product['imageUrl'] ?? product['image'],
        };
      }
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      final productId = product['id']?.toString() ?? '';
      if (productId.isEmpty) {
        throw Exception('Product ID is required');
      }

      final price = (product['price'] as num?)?.toDouble() ?? 0.0;
      await _dbService.addToCart(
        productId: productId,
        price: price,
        quantity: quantity,
      );

      await _load();
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> removeItem(String id) async {
    if (!SupabaseService.isInitialized) {
      _items.remove(id);
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      await _dbService.removeFromCart(id);
      await _load();
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> updateQuantity(String id, int quantity) async {
    if (!SupabaseService.isInitialized) {
      if (_items.containsKey(id)) {
        _items[id]!['quantity'] = quantity;
      }
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      await _dbService.updateCartItemQuantity(id, quantity);
      await _load();
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> clear() async {
    if (!SupabaseService.isInitialized) {
      _items.clear();
      notifyListeners();
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      await _dbService.clearCart();
      await _load();
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await _load();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
