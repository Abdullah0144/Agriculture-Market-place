// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/orders_provider.dart';
import '../../route_generator.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/crop_card.dart';
import '../../widgets/top_appbar.dart';
import '../../widgets/app_badge.dart';
import '../../widgets/empty_state.dart';
import '../../theme/theme.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final _searchController = TextEditingController();
  String _query = '';
  String _sort = 'name';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (!auth.isLoggedIn) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          RouteGenerator.roleSelection,
          (_) => false,
        );
        return;
      }
      // Set role for orders provider so it loads customer orders
      context.read<OrdersProvider>().setUserRole('Customer');
      // Load all products for customers (no farmerId filter)
      _loadProducts();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Load products with current search and sort filters (server-side)
  void _loadProducts() {
    context.read<ProductProvider>().loadProducts(
      searchQuery: _query, // Pass empty string to clear, non-empty to search
      sortBy: _sort,
    );
  }

  /// Debounced search to avoid too many requests
  void _onSearchChanged(String value) {
    setState(() => _query = value.toLowerCase());
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _loadProducts();
    });
  }

  /// Clear search and reload all products
  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
    _loadProducts();
  }

  /// Handle sort change
  void _onSortChanged(String? value) {
    if (value != null && value != _sort) {
      setState(() => _sort = value);
      _loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final fav = context.watch<FavoritesProvider>();

    // Products are already filtered and sorted server-side
    final crops = productProvider.products;

    return PopScope(
      canPop: false, // Prevent back navigation to login screen
      child: Scaffold(
        appBar: TopAppBar(
          title: 'Browse Crops',
          showBackButton: false, // No back button on home screen
          actions: [
            // Orders button with pending count badge
            Consumer<OrdersProvider>(
              builder: (context, orders, _) {
                return AppBadge(
                  count: orders.pendingOrdersCount,
                  child: IconButton(
                    tooltip: 'My Orders',
                    onPressed: () =>
                        Navigator.pushNamed(context, RouteGenerator.orders),
                    icon: const Icon(Icons.receipt_long_outlined),
                  ),
                );
              },
            ),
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
            IconButton(
              tooltip: 'Wishlist',
              onPressed: () =>
                  Navigator.pushNamed(context, RouteGenerator.wishlist),
              icon: const Icon(Icons.favorite_outline_rounded),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () =>
                  Navigator.pushNamed(context, RouteGenerator.settings),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        body: productProvider.initialized
            ? Column(
                children: [
                  // Search and filter bar
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(
                        bottom: BorderSide(
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search crops...',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 20,
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 20),
                                      onPressed: _clearSearch,
                                      tooltip: 'Clear search',
                                    )
                                  : null,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.md,
                              ),
                            ),
                            onChanged: _onSearchChanged,
                          ),
                        ),
                        AppSpacing.horizontalGapMd,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            borderRadius: AppSpacing.borderRadiusMd,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _sort,
                              icon: const Icon(
                                Icons.unfold_more_rounded,
                                size: 18,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'name',
                                  child: Text('Name'),
                                ),
                                DropdownMenuItem(
                                  value: 'priceLow',
                                  child: Text('Price ↑'),
                                ),
                                DropdownMenuItem(
                                  value: 'priceHigh',
                                  child: Text('Price ↓'),
                                ),
                              ],
                              onChanged: _onSortChanged,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: crops.isEmpty
                        ? const EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'No crops found',
                            subtitle:
                                'Try adjusting your search or check back later',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            itemCount: crops.length,
                            itemBuilder: (context, index) {
                              final crop = crops[index];
                              // Products from Supabase always have an id
                              final resolvedId = (crop['id'] ?? '').toString();

                              return CropCard(
                                title: crop['title'],
                                image: crop['image'] ?? crop['image_url'],
                                isLocal:
                                    crop['isLocal'] ??
                                    crop['is_local'] ??
                                    false,
                                imageData: crop['imageData'],
                                price: (crop['price'] as num?)?.toDouble() ?? 0,
                                quantity: crop['quantity'] ?? 0,
                                isFavorite:
                                    resolvedId.isNotEmpty &&
                                    fav.contains(resolvedId),
                                onFavoriteTap: () async {
                                  if (resolvedId.isNotEmpty) {
                                    await context
                                        .read<FavoritesProvider>()
                                        .toggle(resolvedId);
                                  }
                                },
                                onAddToCart: () {
                                  context.read<CartProvider>().addItem(
                                    crop,
                                    quantity: 1,
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to cart'),
                                    ),
                                  );
                                },
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    RouteGenerator.cropDetail,
                                    arguments: {'crop': crop, 'canEdit': false},
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
    );
  }
}
