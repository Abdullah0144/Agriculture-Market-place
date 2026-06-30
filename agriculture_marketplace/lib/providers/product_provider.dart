import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/supabase_service.dart';

/// ProductProvider supports two modes:
/// - Supabase-backed via `ProductService` when `SupabaseService` is initialized
/// - Local `CropDBLayer` fallback (legacy)
class ProductProvider extends ChangeNotifier {
  final _service = ProductService();

  List<Map<String, dynamic>> _localProducts = [];

  // Remember the last filters used for reloading
  String? _lastFarmerId;
  String? _lastSearchQuery;
  String? _lastSortBy;

  ProductProvider() {
    if (SupabaseService.isInitialized) {
      loadProducts();
    }
  }

  List<Map<String, dynamic>> get products => _localProducts;

  bool get initialized => true;

  /// Load products from Supabase with optional filters
  /// [farmerId] - Filter by farmer ID (for farmer home screen)
  /// [searchQuery] - Search by title (empty string clears the filter)
  /// [sortBy] - Sort order: 'name', 'priceLow', 'priceHigh'
  /// [clearFilters] - If true, clears all cached filters before applying new ones
  Future<void> loadProducts({
    String? farmerId,
    String? searchQuery,
    String? sortBy,
    bool clearFilters = false,
  }) async {
    // Clear all cached filters if requested
    if (clearFilters) {
      _lastFarmerId = null;
      _lastSearchQuery = null;
      _lastSortBy = null;
    }

    // Remember filters for reload - handle explicit empty string to clear search
    if (farmerId != null) _lastFarmerId = farmerId;
    if (searchQuery != null) {
      _lastSearchQuery = searchQuery.isEmpty ? null : searchQuery;
    }
    if (sortBy != null) _lastSortBy = sortBy;

    try {
      final items = await _service.getProducts(
        farmerId: farmerId ?? _lastFarmerId,
        searchQuery: searchQuery?.isEmpty == true
            ? null
            : (searchQuery ?? _lastSearchQuery),
        sortBy: sortBy ?? _lastSortBy,
      );
      _localProducts = items.map((p) => p.toJson()).toList();
    } catch (e) {
      _localProducts = [];
    }
    notifyListeners();
  }

  /// Reload products with previously used filters
  Future<void> _reloadProducts() async {
    await loadProducts(
      farmerId: _lastFarmerId,
      searchQuery: _lastSearchQuery,
      sortBy: _lastSortBy,
    );
  }

  Future<void> addProduct(Map<String, dynamic> product) async {
    final title = product['title'] ?? product['name'] ?? '';
    final description = product['description'] ?? '';
    final price = (product['price'] as num?)?.toDouble() ?? 0.0;
    final quantity = (product['quantity'] as num?)?.toInt() ?? 0;
    var imageUrl = product['image_url'] ?? product['image'];
    final imageData = product['imageData'];

    // Handle image upload if raw data is provided and we have Supabase
    if (imageData != null && SupabaseService.isInitialized) {
      try {
        final bytes = base64Decode(imageData);
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await _service.uploadProductImageFromBytes(bytes, fileName);
      } catch (e) {
        debugPrint('Failed to upload image in provider: $e');
        // Fallback to local image if upload fails
      }
    }

    await _service.addProduct(
      title: title,
      description: description,
      price: price,
      quantity: quantity,
      imageUrl: imageUrl,
      isLocal: false,
    );

    await _reloadProducts();
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    var imageUrl = data['image_url'] ?? data['image'];
    final imageData = data['imageData'];

    // Handle image upload if raw data is provided and we have Supabase
    if (imageData != null && SupabaseService.isInitialized) {
      try {
        final bytes = base64Decode(imageData);
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await _service.uploadProductImageFromBytes(bytes, fileName);
      } catch (e) {
        debugPrint('Failed to upload image in provider: $e');
      }
    }

    await _service.updateProduct(
      id,
      title: data['title'] ?? data['name'],
      description: data['description'],
      price: (data['price'] as num?)?.toDouble(),
      quantity: (data['quantity'] as num?)?.toInt(),
      imageUrl: imageUrl,
      isLocal: data['isLocal'],
    );
    await _reloadProducts();
  }

  Future<void> deleteProduct(String id) async {
    await _service.deleteProduct(id);
    await _reloadProducts();
  }

  Map<String, dynamic>? getById(String id) {
    try {
      return _localProducts.firstWhere(
        (p) => (p['id']?.toString() ?? '') == id,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
