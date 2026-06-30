// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/orders_provider.dart';
import '../../route_generator.dart';
import '../../widgets/top_appbar.dart';
import '../../widgets/crop_card.dart';
import '../../widgets/empty_state.dart';
import '../../theme/theme.dart';
import '../../services/supabase_service.dart';
import 'edit_crop_screen.dart';
import 'farmer_orders_screen.dart';

class FarmerHome extends StatefulWidget {
  const FarmerHome({super.key});

  @override
  State<FarmerHome> createState() => _FarmerHomeState();
}

class _FarmerHomeState extends State<FarmerHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // The callback runs after the first frame; using `context` here is
      // safe because we check `mounted`.
      final auth = context.read<AuthProvider>();
      if (!auth.isLoggedIn) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          RouteGenerator.roleSelection,
          (_) => false,
        );
        return;
      }

      // Set role for orders provider so it loads farmer orders
      context.read<OrdersProvider>().setUserRole('Farmer');

      // Load only this farmer's crops
      final userId = SupabaseService.currentUser?.id;
      if (userId != null) {
        context.read<ProductProvider>().loadProducts(farmerId: userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProv = context.watch<ProductProvider>();
    final crops = productProv.products;

    return PopScope(
      canPop: false, // Prevent back navigation to login screen
      child: Scaffold(
        appBar: TopAppBar(
          title: 'My Crops',
          showBackButton: false, // No back button on home screen
          actions: [
            IconButton(
              tooltip: 'Orders',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FarmerOrdersScreen()),
                );
              },
              icon: const Icon(Icons.receipt_long_outlined),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () =>
                  Navigator.pushNamed(context, RouteGenerator.settings),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final provider = context.read<ProductProvider>();
            final result = await Navigator.pushNamed(
              context,
              RouteGenerator.postCrop,
            );

            if (!mounted) return;

            if (result != null && result is Map<String, dynamic>) {
              await provider.addProduct(result);
            }
          },
          child: const Icon(Icons.add),
        ),
        body: productProv.initialized
            ? crops.isEmpty
                  ? const EmptyState(
                      icon: Icons.eco_outlined,
                      title: 'No crops yet',
                      subtitle: 'Tap + to add your first crop listing',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      itemCount: crops.length,
                      itemBuilder: (context, index) {
                        final crop = crops[index];

                        return CropCard(
                          title: crop['title'],
                          image: crop['image'] ?? crop['image_url'],
                          isLocal: crop['isLocal'] ?? false,
                          imageData: crop['imageData'],
                          price: (crop['price'] as num?)?.toDouble() ?? 0,
                          quantity: crop['quantity'] ?? 0,
                          onTap: () async {
                            final provider = context.read<ProductProvider>();
                            final result = await Navigator.pushNamed(
                              context,
                              RouteGenerator.cropDetail,
                              arguments: {'crop': crop, 'canEdit': true},
                            );

                            if (!mounted) return;

                            if (result is Map<String, dynamic>) {
                              if (result['action'] == 'deleted' &&
                                  crop['id'] != null) {
                                await provider.deleteProduct(crop['id']);
                              } else if (result['action'] == 'updated' &&
                                  crop['id'] != null &&
                                  result['data'] != null) {
                                await provider.updateProduct(
                                  crop['id'],
                                  result['data'],
                                );
                              }
                            }
                          },
                          onEditTap: () async {
                            final provider = context.read<ProductProvider>();
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditCropScreen(crop: crop),
                              ),
                            );

                            if (!mounted) return;

                            if (updated != null && crop['id'] != null) {
                              await provider.updateProduct(crop['id'], updated);
                            }
                          },
                          onDeleteTap: () async {
                            if (crop['id'] != null) {
                              await context
                                  .read<ProductProvider>()
                                  .deleteProduct(crop['id']);
                            }
                          },
                        );
                      },
                    )
            : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
    );
  }
}
