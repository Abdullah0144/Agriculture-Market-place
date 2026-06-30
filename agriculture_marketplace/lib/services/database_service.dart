import 'supabase_service.dart';

/// Database service for general database operations
class DatabaseService {
  // Use lazy initialization to avoid accessing client before Supabase is initialized
  dynamic get _supabase =>
      SupabaseService.isInitialized ? SupabaseService.client : null;

  /// Get user's cart
  Future<Map<String, dynamic>?> getCart() async {
    if (_supabase == null) return null;
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final cart = await _supabase
          .from('carts')
          .select('*, cart_items(*, products(*))')
          .eq('user_id', user.id)
          .maybeSingle();

      return cart;
    } catch (e) {
      return null;
    }
  }

  /// Create or get user's cart
  Future<String> getOrCreateCart() async {
    if (_supabase == null) {
      throw Exception('Supabase not initialized');
    }
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Try to get existing cart
      final existing = await _supabase
          .from('carts')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (existing != null) {
        return existing['id'] as String;
      }

      // Create new cart
      final newCart = await _supabase
          .from('carts')
          .insert({'user_id': user.id})
          .select('id')
          .single();

      return newCart['id'] as String;
    } catch (e) {
      throw Exception('Failed to get or create cart: ${e.toString()}');
    }
  }

  /// Add item to cart
  Future<void> addToCart({
    required String productId,
    required double price,
    required int quantity,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final cartId = await getOrCreateCart();

      // Check if item already exists in cart
      final existing = await _supabase
          .from('cart_items')
          .select('id, quantity')
          .eq('cart_id', cartId)
          .eq('product_id', productId)
          .maybeSingle();

      if (existing != null) {
        // Update quantity
        await _supabase
            .from('cart_items')
            .update({'quantity': (existing['quantity'] as int) + quantity})
            .eq('id', existing['id']);
      } else {
        // Add new item
        await _supabase.from('cart_items').insert({
          'cart_id': cartId,
          'product_id': productId,
          'price': price,
          'quantity': quantity,
          'metadata': metadata ?? {},
        });
      }
    } catch (e) {
      throw Exception('Failed to add to cart: ${e.toString()}');
    }
  }

  /// Remove item from cart
  Future<void> removeFromCart(String cartItemId) async {
    try {
      await _supabase.from('cart_items').delete().eq('id', cartItemId);
    } catch (e) {
      throw Exception('Failed to remove from cart: ${e.toString()}');
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity(String cartItemId, int quantity) async {
    try {
      if (quantity <= 0) {
        await removeFromCart(cartItemId);
        return;
      }

      await _supabase
          .from('cart_items')
          .update({'quantity': quantity})
          .eq('id', cartItemId);
    } catch (e) {
      throw Exception('Failed to update cart item: ${e.toString()}');
    }
  }

  /// Clear cart
  Future<void> clearCart() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final cart = await _supabase
          .from('carts')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      if (cart != null) {
        await _supabase.from('cart_items').delete().eq('cart_id', cart['id']);
      }
    } catch (e) {
      throw Exception('Failed to clear cart: ${e.toString()}');
    }
  }

  /// Get user's favorites
  Future<List<Map<String, dynamic>>> getFavorites() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final favorites = await _supabase
          .from('favorites')
          .select('*, products(*)')
          .eq('user_id', user.id);

      return List<Map<String, dynamic>>.from(favorites);
    } catch (e) {
      return [];
    }
  }

  /// Add to favorites
  Future<void> addToFavorites(String productId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _supabase.from('favorites').insert({
        'user_id': user.id,
        'product_id': productId,
      });
    } catch (e) {
      // Ignore duplicate errors
      if (!e.toString().contains('duplicate')) {
        throw Exception('Failed to add to favorites: ${e.toString()}');
      }
    }
  }

  /// Remove from favorites
  Future<void> removeFromFavorites(String productId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', user.id)
          .eq('product_id', productId);
    } catch (e) {
      throw Exception('Failed to remove from favorites: ${e.toString()}');
    }
  }

  /// Check if product is favorited
  Future<bool> isFavorited(String productId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      final favorite = await _supabase
          .from('favorites')
          .select('id')
          .eq('user_id', user.id)
          .eq('product_id', productId)
          .maybeSingle();

      return favorite != null;
    } catch (e) {
      return false;
    }
  }
}
