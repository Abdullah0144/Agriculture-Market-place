/// Product model for crops/products
class ProductModel {
  final String id;
  final String title;
  final String? description;
  final double price;
  final int quantity;
  final String? imageUrl;
  final bool isLocal;
  final String? farmerId;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    required this.quantity,
    this.imageUrl,
    this.isLocal = false,
    this.farmerId,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url']?.toString() ?? json['imageUrl']?.toString(),
      isLocal: json['is_local'] as bool? ?? json['isLocal'] as bool? ?? false,
      farmerId: json['farmer_id']?.toString() ?? json['farmerId']?.toString(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'quantity': quantity,
      'image_url': imageUrl,
      'is_local': isLocal,
      'farmer_id': farmerId,
      'metadata': metadata ?? {},
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper method to convert to the format expected by the UI
  Map<String, dynamic> toUIMap() {
    return {
      'id': id,
      'title': title,
      'description': description ?? '',
      'price': price,
      'quantity': quantity,
      'image': imageUrl,
      'imageUrl': imageUrl,
      'isLocal': isLocal,
    };
  }
}









