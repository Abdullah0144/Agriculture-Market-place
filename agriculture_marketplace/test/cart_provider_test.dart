import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agriculture_marketplace/providers/cart_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CartProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('loads empty and supports add/remove/clear', () async {
      final provider = CartProvider();

      // In demo mode (Supabase not initialized), provider is immediately initialized
      expect(provider.initialized, isTrue);
      expect(provider.itemCount, equals(0));
      expect(provider.totalAmount, equals(0.0));

      final crop = {'id': 'crop1', 'title': 'Apple', 'price': 3.5};
      await provider.addItem(crop, quantity: 2);
      expect(provider.itemCount, equals(1));
      expect(provider.totalAmount, closeTo(7.0, 0.001));

      await provider.addItem(crop, quantity: 1);
      expect(provider.items['crop1']!['quantity'], equals(3));

      await provider.removeItem('crop1');
      expect(provider.itemCount, equals(0));

      await provider.addItem(crop);
      await provider.clear();
      expect(provider.itemCount, equals(0));
    });
  });
}
