import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/favorites_provider.dart';
import '../../providers/cart_provider.dart';
import '../../crop_db_layer.dart';
import '../../widgets/crop_card.dart';
import '../../widgets/top_appbar.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/empty_state.dart';
import '../../theme/theme.dart';
import '../../route_generator.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final cropDB = context.watch<CropDBLayer>();
    final ids = fav.all;

    // Ensure we compare string ids since favorites are stored as strings
    final items = cropDB.crops.where((c) {
      final id = c['id']?.toString() ?? '';
      final titleKey = 'title:${c['title'] ?? ''}';
      return (id.isNotEmpty && ids.contains(id)) || ids.contains(titleKey);
    }).toList();

    return Scaffold(
      appBar: TopAppBar(
        title: 'Wishlist',
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, _) {
              return AppBadge(
                count: cart.itemCount,
                child: IconButton(
                  tooltip: 'Cart',
                  onPressed: () =>
                      Navigator.pushNamed(context, RouteGenerator.cart),
                  icon: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your wishlist is empty',
              subtitle: 'Save items you want to buy later',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final crop = items[i];
                final idKey = crop['id']?.toString() ?? '';
                final titleKey = 'title:${crop['title'] ?? ''}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: CropCard(
                    title: crop['title'],
                    image: crop['image'],
                    isLocal: crop['isLocal'] ?? false,
                    imageData: crop['imageData'],
                    price: (crop['price'] as num?)?.toDouble() ?? 0,
                    quantity: crop['quantity'] ?? 0,
                    isFavorite: fav.contains(idKey) || fav.contains(titleKey),
                    onFavoriteTap: () =>
                        fav.toggle(idKey.isNotEmpty ? idKey : titleKey),
                    onAddToCart: () {
                      context.read<CartProvider>().addItem(crop, quantity: 1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added to cart')),
                      );
                    },
                    onTap: () => Navigator.pushNamed(
                      context,
                      RouteGenerator.cropDetail,
                      arguments: {'crop': crop, 'canEdit': false},
                    ),
                  ),
                );
              },
            ),
    );
  }
}
