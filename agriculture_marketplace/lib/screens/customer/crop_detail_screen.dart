import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/favorites_provider.dart';
import '../../providers/cart_provider.dart';
import '../../crop_db_layer.dart';
import '../../theme/theme.dart';
import '../../widgets/app_badge.dart';
import '../../route_generator.dart';
import '../common/chat_screen.dart';

class CropDetailScreen extends StatelessWidget {
  const CropDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final Map<String, dynamic> crop = args['crop'] ?? {};
    final bool canEdit = args['canEdit'] ?? false;
    final fav = context.watch<FavoritesProvider>();
    final cropDB = context.read<CropDBLayer>();
    final theme = Theme.of(context);

    final resolvedId = () {
      final rawId = crop['id'];
      if (rawId != null) return rawId.toString();
      final title = (crop['title'] ?? '').toString();
      try {
        final match = cropDB.crops.firstWhere(
          (c) => (c['title'] ?? '') == title,
          orElse: () => {},
        );
        if (match.isNotEmpty && match['id'] != null)
          return match['id'].toString();
      } catch (_) {}
      if (title.isNotEmpty) return 'title:$title';
      return '';
    }();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // App bar with image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: theme.colorScheme.surface,
            foregroundColor: theme.colorScheme.onSurface,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImage(crop, theme),
            ),
            actions: canEdit
                ? [
                    IconButton(
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        final updated = await Navigator.pushNamed(
                          context,
                          RouteGenerator.editCrop,
                          arguments: {'crop': crop},
                        );
                        if (updated != null) {
                          navigator.pop({'action': 'updated', 'data': updated});
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete crop?'),
                            content: const Text(
                              'This will remove the crop for everyone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: theme.colorScheme.error,
                                ),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          navigator.pop({'action': 'deleted'});
                        }
                      },
                    ),
                  ]
                : [
                    IconButton(
                      tooltip: fav.contains(resolvedId)
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      icon: Icon(
                        fav.contains(resolvedId)
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline_rounded,
                        color: fav.contains(resolvedId)
                            ? AppColors.favorite
                            : null,
                      ),
                      onPressed: resolvedId.isEmpty
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              await context.read<FavoritesProvider>().toggle(
                                resolvedId,
                              );
                              final nowFav = fav.contains(resolvedId);
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    nowFav
                                        ? 'Added to wishlist'
                                        : 'Removed from wishlist',
                                  ),
                                  duration: const Duration(seconds: 1),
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
                            onPressed: () => Navigator.pushNamed(
                              context,
                              RouteGenerator.cart,
                            ),
                            icon: const Icon(Icons.shopping_cart_outlined),
                          ),
                        );
                      },
                    ),
                  ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and price row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              crop['title'] ?? 'Crop',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            AppSpacing.verticalGapSm,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusSm,
                                ),
                              ),
                              child: Text(
                                '${(crop['quantity'] ?? 0)} kg available',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${(crop['price'] ?? 0).toString()}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: AppColors.priceTag,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'per kg',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  AppSpacing.verticalGapXxl,

                  // Description section
                  Text(
                    'About this product',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AppSpacing.verticalGapSm,
                  Text(
                    crop['description'] ??
                        'Fresh and locally sourced produce. Harvested with care and delivered straight from the farm to your table.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      height: 1.6,
                    ),
                  ),

                  AppSpacing.verticalGapXxl,

                  // Features
                  _FeatureRow(
                    icon: Icons.eco_outlined,
                    title: 'Organic',
                    subtitle: 'No artificial chemicals',
                  ),
                  AppSpacing.verticalGapMd,
                  _FeatureRow(
                    icon: Icons.location_on_outlined,
                    title: 'Local Farm',
                    subtitle: 'Sourced within 50km',
                  ),
                  AppSpacing.verticalGapMd,
                  _FeatureRow(
                    icon: Icons.access_time_rounded,
                    title: 'Fresh Daily',
                    subtitle: 'Harvested same day',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom action bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Get farmer ID from crop data
                    final farmerId =
                        crop['farmer_id']?.toString() ??
                        crop['farmerId']?.toString();
                    if (farmerId == null || farmerId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Cannot contact farmer - no farmer info available',
                          ),
                        ),
                      );
                      return;
                    }

                    // Navigate to chat with farmer
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          conversationId: null, // Will create new conversation
                          otherUserId: farmerId,
                          title:
                              'Farmer', // Could fetch farmer name if available
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: const Text('Chat'),
                ),
              ),
              AppSpacing.horizontalGapMd,
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<CartProvider>().addItem(crop, quantity: 1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to cart')),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                  label: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(Map<String, dynamic> crop, ThemeData theme) {
    // Check all possible image fields
    final image = crop['image'] ?? crop['image_url'] ?? crop['imageUrl'];
    final isLocal = crop['isLocal'] ?? crop['is_local'] ?? false;
    final imageData = crop['imageData'];

    Widget buildPlaceholder() {
      return Container(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        child: Center(
          child: Icon(
            Icons.eco_outlined,
            size: 64,
            color: theme.colorScheme.primary.withValues(alpha: 0.4),
          ),
        ),
      );
    }

    // First check for base64 image data (local uploads)
    if (imageData != null && imageData is String && imageData.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(imageData),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => buildPlaceholder(),
        );
      } catch (_) {
        // Fall through to other options
      }
    }

    if (isLocal) {
      if (kIsWeb && imageData != null) {
        return Image.memory(
          base64Decode(imageData),
          width: double.infinity,
          fit: BoxFit.cover,
        );
      }
      if (image is String &&
          !image.startsWith('http') &&
          !image.startsWith('assets')) {
        return Image.file(
          File(image),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => buildPlaceholder(),
        );
      }
    }

    if (image is String && image.isNotEmpty) {
      if (image.startsWith('http')) {
        return Image.network(
          image,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => buildPlaceholder(),
        );
      }
      if (image.startsWith('assets')) {
        return Image.asset(
          image,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => buildPlaceholder(),
        );
      }
    }

    return buildPlaceholder();
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Icon(icon, size: 20, color: theme.colorScheme.primary),
        ),
        AppSpacing.horizontalGapMd,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
