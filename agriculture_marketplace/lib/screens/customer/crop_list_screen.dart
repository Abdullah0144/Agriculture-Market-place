import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../crop_db_layer.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/crop_card.dart';
import '../../widgets/top_appbar.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/empty_state.dart';
import '../../theme/theme.dart';
import '../../route_generator.dart';

class CropListScreen extends StatelessWidget {
  final String? category;
  final String? searchQuery;

  const CropListScreen({super.key, this.category, this.searchQuery});

  @override
  Widget build(BuildContext context) {
    final cropDB = context.watch<CropDBLayer>();
    final fav = context.watch<FavoritesProvider>();

    final title =
        category ?? (searchQuery != null ? 'Search Results' : 'All Crops');

    final crops = cropDB.crops.where((crop) {
      if (category != null && category!.isNotEmpty) {
        // Assuming crops have a category field, or we filter by title/description
        // For now, let's just return all if category matches nothing specific
        // Or implement category logic if data supports it
        return true;
      }
      if (searchQuery != null && searchQuery!.isNotEmpty) {
        final query = searchQuery!.toLowerCase();
        final title = (crop['title'] ?? '').toString().toLowerCase();
        final desc = (crop['description'] ?? '').toString().toLowerCase();
        return title.contains(query) || desc.contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: TopAppBar(
        title: title,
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
      body: crops.isEmpty
          ? EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No crops found',
              subtitle: searchQuery != null
                  ? 'Try searching for something else'
                  : 'Check back later for new produce',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: crops.length,
              itemBuilder: (context, i) {
                final crop = crops[i];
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
