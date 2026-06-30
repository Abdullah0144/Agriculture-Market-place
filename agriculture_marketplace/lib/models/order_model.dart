/// Order model for customer orders
class OrderModel {
  final String id;
  final String userId;
  final String status; // 'pending', 'awaiting_payment', 'paid', 'cancelled'
  final double total;
  final String currency;
  final String? paymentId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? paidAt;
  final List<OrderItem> items;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.total,
    this.currency = 'usd',
    this.paymentId,
    required this.createdAt,
    required this.updatedAt,
    this.paidAt,
    this.items = const [],
  });

  /// Generate a user-friendly order number from the UUID and timestamp
  /// Format: ORD-YYYYMMDD-XXXX where XXXX is derived from UUID
  String get orderNumber {
    final datePart =
        '${createdAt.year}${createdAt.month.toString().padLeft(2, '0')}${createdAt.day.toString().padLeft(2, '0')}';
    final cleanId = id.replaceAll('-', '').toUpperCase();
    final shortRef = cleanId.length >= 4
        ? cleanId.substring(cleanId.length - 4)
        : cleanId.padLeft(4, '0');
    return 'ORD-$datePart-$shortRef';
  }

  /// Get a short reference ID (last 8 characters of UUID)
  String get shortId {
    final cleanId = id.replaceAll('-', '').toUpperCase();
    return cleanId.length >= 8
        ? cleanId.substring(cleanId.length - 8)
        : cleanId;
  }

  /// Format the payment ID for display (hide most of it)
  String get displayPaymentId {
    if (paymentId == null || paymentId!.isEmpty) return 'N/A';
    if (paymentId!.length <= 8) return paymentId!;
    return '${paymentId!.substring(0, 4)}...${paymentId!.substring(paymentId!.length - 4)}';
  }

  /// Get formatted date string
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  /// Get formatted date and time string
  String get formattedDateTime {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  /// Get status display text (capitalized)
  String get statusDisplay {
    if (status.isEmpty) return 'Pending';
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  /// Get total items count
  int get totalItems {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'usd',
      paymentId:
          json['payment_id']?.toString() ?? json['paymentId']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      items: json['order_items'] != null
          ? (json['order_items'] as List)
                .map((item) => OrderItem.fromJson(item))
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'status': status,
      'total': total,
      'currency': currency,
      'payment_id': paymentId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'order_items': items.map((item) => item.toJson()).toList(),
    };
  }
}

/// Order item model
class OrderItem {
  final String id;
  final String orderId;
  final String? productId;
  final String? productKey;
  final String title;
  final double price;
  final int quantity;
  final Map<String, dynamic>? metadata;

  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    this.productKey,
    required this.title,
    required this.price,
    required this.quantity,
    this.metadata,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id']?.toString() ?? '',
      orderId:
          json['order_id']?.toString() ?? json['orderId']?.toString() ?? '',
      productId:
          json['product_id']?.toString() ?? json['productId']?.toString(),
      productKey:
          json['product_key']?.toString() ?? json['productKey']?.toString(),
      title: json['title']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_key': productKey,
      'title': title,
      'price': price,
      'quantity': quantity,
      'metadata': metadata ?? {},
    };
  }
}
