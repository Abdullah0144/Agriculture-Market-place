import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'services/product_service.dart';

/// Minimal compatibility layer so legacy screens that expect a `CropDBLayer`
/// provider work without migrating every screen immediately.
///
/// This is a lightweight adapter that loads products via `ProductService`
/// and exposes a `crops` list and `initialized` flag.
class CropDBLayer extends ChangeNotifier {
  final ProductService _service = ProductService();
  List<Map<String, dynamic>> _crops = [];
  bool _initialized = false;

  CropDBLayer() {
    _load();
  }

  List<Map<String, dynamic>> get crops => _crops;
  bool get initialized => _initialized;

  Future<void> _load() async {
    try {
      final items = await _service.getProducts();
      _crops = items.map((p) => p.toJson()).toList();
    } catch (_) {
      _crops = [];
    }
    _initialized = true;
    notifyListeners();
  }

  /// Public refresh helper
  Future<void> refresh() async {
    await _load();
  }

  /// Add a simple crop with just name and price (used by AddCropScreen)
  Future<void> addSimpleCrop(String name, double price) async {
    try {
      await _service.addProduct(
        title: name,
        price: price,
        quantity: 1,
        description: '',
      );
      await refresh();
    } catch (e) {
      debugPrint('Error adding crop: $e');
    }
  }
}
