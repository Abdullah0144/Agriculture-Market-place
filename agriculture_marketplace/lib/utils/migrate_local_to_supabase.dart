import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/supabase_service.dart';
import '../services/product_service.dart';
import '../services/database_service.dart';
import '../models/product_model.dart';

/// Helper to perform a one-time migration of local SharedPreferences data
/// into Supabase tables. Intended to be called once by a developer or via
/// an admin-only UI when the user is authenticated.

final _productService = ProductService();
final _dbService = DatabaseService();

Future<void> migrateProductsFromLocal() async {
  if (!SupabaseService.isInitialized) {
    throw Exception('Supabase not initialized');
  }
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('farmer_crops');
  if (raw == null) return;

  try {
    final list = jsonDecode(raw) as List<dynamic>;
    for (final entry in list) {
      if (entry is Map<String, dynamic>) {
        final title = (entry['title'] ?? '') as String;
        final price = (entry['price'] is num) ? (entry['price'] as num).toDouble() : 0.0;
        final quantity = (entry['quantity'] is int) ? entry['quantity'] as int : (entry['quantity'] as num?)?.toInt() ?? 0;
        final description = entry['description'] as String?;
        final image = entry['image'] as String?;

        // Skip empty titles
        if (title.trim().isEmpty) continue;

        // Check if a product with same title+price exists
        final existing = await _productService.getProducts(searchQuery: title);
        ProductModel? match;
        try {
          match = existing.firstWhere((p) => p.title.toLowerCase() == title.toLowerCase() && p.price == price);
        } catch (_) {
          match = null;
        }

        if (match != null) {
          // Update quantity if needed
          continue;
        }

        // If image is a local asset path, keep it in metadata and mark as local
        String? imageUrl;
        bool isLocal = false;
        if (image != null && image.startsWith('assets/')) {
          isLocal = true;
        } else if (image != null && image.startsWith('http')) {
          imageUrl = image;
        }

        await _productService.addProduct(
          title: title,
          description: description,
          price: price,
          quantity: quantity,
          imageUrl: imageUrl,
          isLocal: isLocal,
          metadata: {'migrated_from_local': true, 'source_image': image},
        );
      }
    }
  } catch (e) {
    rethrow;
  }
}

Future<void> migrateFavoritesFromLocal() async {
  if (!SupabaseService.isInitialized) {
    throw Exception('Supabase not initialized');
  }

  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('favorites_list');
  if (raw == null) return;

  try {
    final list = List<String>.from(jsonDecode(raw));
    final user = SupabaseService.currentUser;
    if (user == null) throw Exception('User not authenticated');

    for (final key in list) {
      // Try treat key as UUID first
      String? productId;

      try {
        final byId = await _productService.getProductById(key);
        if (byId != null) productId = byId.id;
      } catch (_) {}

      if (productId == null) {
        // Try find by title
        final results = await _productService.getProducts(searchQuery: key);
        try {
          final exact = results.firstWhere((p) => p.title.toLowerCase() == key.toLowerCase());
          productId = exact.id;
        } catch (_) {
          // no match
        }
      }

      if (productId != null) {
        try {
          await _dbService.addToFavorites(productId);
        } catch (_) {
          // ignore
        }
      } else {
        // Create a favorites row referencing product_key
        try {
          await SupabaseService.client.from('favorites').insert({
            'user_id': user.id,
            'product_key': key,
          });
        } catch (_) {
          // ignore
        }
      }
    }
  } catch (e) {
    rethrow;
  }
}

/// Convenience entrypoint that runs both migrations. Call after Supabase
/// initialization and user sign-in.
Future<void> migrateLocalToSupabase() async {
  await migrateProductsFromLocal();
  await migrateFavoritesFromLocal();
}
