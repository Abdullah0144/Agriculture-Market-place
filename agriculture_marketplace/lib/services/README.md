# Supabase Services API Reference

Quick reference guide for all Supabase services.

## AuthService

### Methods

```dart
// Sign up a new user
Future<String?> signup({
  required String name,
  required String email,
  required String password,
  required String role, // 'Farmer' or 'Customer'
})

// Sign in
Future<String?> login({
  required String email,
  required String password,
})

// Sign out
Future<void> logout()

// Get current user
Future<UserModel?> getCurrentUser()

// Update profile
Future<String?> updateProfile({
  String? name,
  String? email,
  String? profileImageUrl,
})

// Properties
bool get isAuthenticated
String? get currentRole
Stream<AuthState> get authStateChanges
```

## ProductService

### Methods

```dart
// Get all products
Future<List<ProductModel>> getProducts({
  String? farmerId,
  String? searchQuery,
  String? sortBy, // 'priceLow', 'priceHigh', or null
})

// Get product by ID
Future<ProductModel?> getProductById(String id)

// Add product (farmers only)
Future<ProductModel> addProduct({
  required String title,
  String? description,
  required double price,
  required int quantity,
  String? imageUrl,
  bool isLocal = false,
  Map<String, dynamic>? metadata,
})

// Update product
Future<ProductModel> updateProduct(
  String id, {
  String? title,
  String? description,
  double? price,
  int? quantity,
  String? imageUrl,
  bool? isLocal,
  Map<String, dynamic>? metadata,
})

// Delete product
Future<void> deleteProduct(String id)

// Upload image
Future<String> uploadProductImage(dynamic file, String fileName)
Future<String> uploadProductImageFromBytes(List<int> imageBytes, String fileName)
```

## DatabaseService

### Methods

```dart
// Cart operations
Future<Map<String, dynamic>?> getCart()
Future<String> getOrCreateCart()
Future<void> addToCart({
  required String productId,
  required double price,
  required int quantity,
  Map<String, dynamic>? metadata,
})
Future<void> removeFromCart(String cartItemId)
Future<void> updateCartItemQuantity(String cartItemId, int quantity)
Future<void> clearCart()

// Favorites operations
Future<List<Map<String, dynamic>>> getFavorites()
Future<void> addToFavorites(String productId)
Future<void> removeFromFavorites(String productId)
Future<bool> isFavorited(String productId)
```

## OrderService

### Methods

```dart
// Create order from cart
Future<OrderModel> createOrder({
  required List<Map<String, dynamic>> items,
  required double total,
  String currency = 'usd',
})

// Get order by ID
Future<OrderModel?> getOrderById(String orderId)

// Get user orders
Future<List<OrderModel>> getUserOrders()

// Get all orders (for farmers)
Future<List<OrderModel>> getAllOrders()

// Update order status
Future<OrderModel> updateOrderStatus(
  String orderId,
  String status, {
  String? paymentId,
})

// Cancel order
Future<void> cancelOrder(String orderId)
```

## ChatService

### Methods

```dart
// Get conversations
Future<List<Map<String, dynamic>>> getConversations()

// Get messages
Future<List<ChatMessage>> getMessages(String conversationId)

// Send message
Future<ChatMessage> sendMessage({
  required String receiverId,
  required String content,
})

// Subscribe to messages (real-time)
RealtimeChannel subscribeToMessages(
  String conversationId,
  void Function(ChatMessage message) onNewMessage,
)

// Unsubscribe
Future<void> unsubscribeFromMessages(RealtimeChannel channel)
```

## Usage Examples

### Authentication

```dart
final authService = AuthService();

// Sign up
final error = await authService.signup(
  name: 'John Doe',
  email: 'john@example.com',
  password: 'password123',
  role: 'Customer',
);

if (error == null) {
  // Success
} else {
  // Handle error
}

// Sign in
final loginError = await authService.login(
  email: 'john@example.com',
  password: 'password123',
);

// Get current user
final user = await authService.getCurrentUser();
print('Logged in as: ${user?.name}');
```

### Products

```dart
final productService = ProductService();

// Get all products
final products = await productService.getProducts();

// Search products
final searchResults = await productService.getProducts(
  searchQuery: 'tomato',
  sortBy: 'priceLow',
);

// Add product (as farmer)
final newProduct = await productService.addProduct(
  title: 'Organic Tomatoes',
  description: 'Fresh organic tomatoes',
  price: 2.50,
  quantity: 100,
);
```

### Cart

```dart
final dbService = DatabaseService();

// Add to cart
await dbService.addToCart(
  productId: 'product-uuid',
  price: 2.50,
  quantity: 3,
);

// Get cart
final cart = await dbService.getCart();

// Remove from cart
await dbService.removeFromCart('cart-item-id');
```

### Orders

```dart
final orderService = OrderService();

// Create order
final order = await orderService.createOrder(
  items: [
    {'product_id': 'uuid', 'title': 'Tomato', 'price': 2.50, 'quantity': 3},
  ],
  total: 7.50,
);

// Get user orders
final orders = await orderService.getUserOrders();

// Update status
await orderService.updateOrderStatus(order.id, 'paid');
```

### Chat

```dart
final chatService = ChatService();

// Send message
final message = await chatService.sendMessage(
  receiverId: 'user-uuid',
  content: 'Hello!',
);

// Get messages
final messages = await chatService.getMessages('conversation-id');

// Subscribe to new messages
final channel = chatService.subscribeToMessages(
  'conversation-id',
  (message) {
    print('New message: ${message.content}');
  },
);
```









