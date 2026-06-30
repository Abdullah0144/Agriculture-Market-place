import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';
import '../models/product_model.dart';

/// Product service for managing crops/products in Supabase
class ProductService {
  final _supabase = SupabaseService.client;

  /// Get all products
  Future<List<ProductModel>> getProducts({
    String? farmerId,
    String? searchQuery,
    String? sortBy,
  }) async {
    try {
      // Build the query step by step
      var query = _supabase.from('products').select();

      // Filter by farmer if provided
      if (farmerId != null) {
        query = query.eq('farmer_id', farmerId);
      }

      // Search by title
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('title', '%$searchQuery%');
      }

      // Sort - apply ordering
      String orderColumn = 'title';
      bool ascending = true;

      if (sortBy == 'priceLow') {
        orderColumn = 'price';
        ascending = true;
      } else if (sortBy == 'priceHigh') {
        orderColumn = 'price';
        ascending = false;
      } else {
        orderColumn = 'title';
        ascending = true;
      }

      // Execute the query with ordering
      final response = await query.order(orderColumn, ascending: ascending);
      return (response as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products: ${e.toString()}');
    }
  }

  /// Get a single product by ID
  Future<ProductModel?> getProductById(String id) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .eq('id', id)
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Add a new product (for farmers)
  Future<ProductModel> addProduct({
    required String title,
    String? description,
    required double price,
    required int quantity,
    String? imageUrl,
    bool isLocal = false,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final productData = {
        'title': title,
        'description': description,
        'price': price,
        'quantity': quantity,
        'image_url': imageUrl,
        'is_local': isLocal,
        'farmer_id': user.id,
        'metadata': metadata ?? {},
      };

      final response = await _supabase
          .from('products')
          .insert(productData)
          .select()
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add product: ${e.toString()}');
    }
  }

  /// Update a product
  Future<ProductModel> updateProduct(
    String id, {
    String? title,
    String? description,
    double? price,
    int? quantity,
    String? imageUrl,
    bool? isLocal,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // First check if product exists and user owns it
      final existing = await _supabase
          .from('products')
          .select('id, farmer_id')
          .eq('id', id)
          .maybeSingle();

      if (existing == null) {
        throw Exception('Product not found');
      }

      if (existing['farmer_id'] != user.id) {
        throw Exception('You do not have permission to update this product');
      }

      final updates = <String, dynamic>{};
      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (price != null) updates['price'] = price;
      if (quantity != null) updates['quantity'] = quantity;
      if (imageUrl != null) updates['image_url'] = imageUrl;
      if (isLocal != null) updates['is_local'] = isLocal;
      if (metadata != null) updates['metadata'] = metadata;

      final response = await _supabase
          .from('products')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return ProductModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update product: ${e.toString()}');
    }
  }

  /// Delete a product
  Future<void> deleteProduct(String id) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _supabase
          .from('products')
          .delete()
          .eq('id', id)
          .eq('farmer_id', user.id); // Ensure user owns the product
    } catch (e) {
      throw Exception('Failed to delete product: ${e.toString()}');
    }
  }

  /// Upload product image to Supabase Storage
  /// Note: filePath should be a local file path (for mobile) or File object
  Future<String> uploadProductImage(dynamic file, String fileName) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Create unique file name
      final uniqueFileName =
          '${user.id}_${DateTime.now().millisecondsSinceEpoch}_$fileName';

      // Upload to Supabase Storage
      await _supabase.storage.from('crop-images').upload(uniqueFileName, file);

      // Get public URL
      final url = _supabase.storage
          .from('crop-images')
          .getPublicUrl(uniqueFileName);

      return url;
    } catch (e) {
      throw Exception('Failed to upload image: ${e.toString()}');
    }
  }

  /// Upload product image from bytes
  Future<String> uploadProductImageFromBytes(
    List<int> imageBytes,
    String fileName,
  ) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception(
          'User not authenticated. Please log in to upload images.',
        );
      }

      // Validate image size (max 5MB)
      if (imageBytes.length > 5 * 1024 * 1024) {
        throw Exception('Image too large. Maximum size is 5MB.');
      }

      final uniqueFileName =
          '${user.id}_${DateTime.now().millisecondsSinceEpoch}_$fileName';

      // Convert List<int> to Uint8List
      final uint8List = Uint8List.fromList(imageBytes);

      await _supabase.storage
          .from('crop-images')
          .uploadBinary(
            uniqueFileName,
            uint8List,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );

      final url = _supabase.storage
          .from('crop-images')
          .getPublicUrl(uniqueFileName);

      return url;
    } on StorageException catch (e) {
      if (e.statusCode == '404' || e.message.contains('not found')) {
        throw Exception(
          'Storage bucket "crop-images" not found. Please create it in Supabase Dashboard > Storage.',
        );
      } else if (e.statusCode == '403' || e.message.contains('policy')) {
        throw Exception(
          'Permission denied. Please check storage policies in Supabase Dashboard.',
        );
      }
      throw Exception('Storage error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to upload image: ${e.toString()}');
    }
  }
}
