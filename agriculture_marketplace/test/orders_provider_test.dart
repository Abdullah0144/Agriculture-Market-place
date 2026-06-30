import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agriculture_marketplace/providers/orders_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OrdersProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('loads initial seed and can add/update orders', () async {
      final provider = OrdersProvider();

      // In demo mode (Supabase not initialized), provider is immediately initialized
      expect(provider.initialized, isTrue);

      // Initial count is 0 in demo mode
      final initialCount = provider.orders.length;
      expect(initialCount, equals(0));

      // Create an order using the new demo-mode-compatible createOrder
      final order = await provider.createOrder(
        items: [
          {
            'id': 'test_product_1',
            'title': 'Test Crop',
            'price': 25.0,
            'quantity': 2,
          },
        ],
        total: 50.0,
        currency: 'usd',
      );

      expect(order.id, isNotEmpty);
      expect(provider.orders.length, equals(1));

      final first = provider.orders.first;
      expect(first.id, equals(order.id));
      expect(first.status, equals('pending'));

      await provider.updateOrderStatus(
        order.id,
        'paid',
        paymentId: 'test_pay_123',
      );
      final updated = provider.orders.firstWhere((o) => o.id == order.id);
      expect(updated.status, equals('paid'));
      expect(updated.paidAt, isNotNull);
    });
  });
}
