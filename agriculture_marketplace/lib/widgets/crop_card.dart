import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// A modern, professional crop card with outlined style and proper image handling.
class CropCard extends StatelessWidget {
  final String title;
  final String? image;
  final bool isLocal;
  final String? imageData;
  final double price;
  final int quantity;
  final VoidCallback? onTap;
  final Widget? leadingWidget;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;
  final bool? isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onAddToCart;

  const CropCard({
    super.key,
    required this.title,
    this.image,
    this.isLocal = false,
    this.imageData,
    this.price = 0,
    this.quantity = 0,
    this.onTap,
    this.leadingWidget,
    this.onEditTap,
    this.onDeleteTap,
    this.isFavorite,
    this.onFavoriteTap,
    this.onAddToCart,
  });

  Widget _buildImage(BuildContext context) {
    final theme = Theme.of(context);
    const double imageSize = 72;
    const double borderRadius = 10;

    try {
      if (leadingWidget != null) return leadingWidget!;

      // First check for base64 image data (local uploads)
      if (imageData != null && imageData!.isNotEmpty) {
        try {
          Uint8List bytes = base64Decode(imageData!);
          return ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image.memory(
              bytes,
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildPlaceholder(theme),
            ),
          );
        } catch (_) {
          // Fall through to other options
        }
      }

      if (image != null && image!.isNotEmpty) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: (image!.startsWith('http'))
              ? Image.network(
                  image!,
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholder(theme),
                )
              : image!.startsWith('assets')
              ? Image.asset(
                  image!,
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildPlaceholder(theme),
                )
              : _buildPlaceholder(theme),
        );
      }
      return _buildPlaceholder(theme);
    } catch (e) {
      return _buildPlaceholder(theme, isError: true);
    }
  }

  Widget _buildPlaceholder(ThemeData theme, {bool isError = false}) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        isError ? Icons.broken_image_outlined : Icons.eco_outlined,
        color: isError
            ? theme.colorScheme.error
            : theme.colorScheme.primary.withValues(alpha: 0.6),
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusMd,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              // Image
              _buildImage(context),
              AppSpacing.horizontalGapMd,

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.verticalGapXs,
                    Text(
                      '\$${price.toStringAsFixed(2)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.priceTag,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppSpacing.verticalGapXs,
                    Text(
                      '$quantity kg available',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Actions
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isFavorite != null)
                    _buildIconButton(
                      context,
                      icon: isFavorite!
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      color: isFavorite! ? AppColors.favorite : null,
                      onPressed: onFavoriteTap,
                      tooltip: 'Favorite',
                    ),
                  if (onAddToCart != null)
                    _buildIconButton(
                      context,
                      icon: Icons.add_shopping_cart_rounded,
                      onPressed: onAddToCart,
                      tooltip: 'Add to cart',
                    ),
                  if (onEditTap != null)
                    _buildIconButton(
                      context,
                      icon: Icons.edit_outlined,
                      onPressed: onEditTap,
                      tooltip: 'Edit',
                    ),
                  if (onDeleteTap != null)
                    _buildIconButton(
                      context,
                      icon: Icons.delete_outline_rounded,
                      color: theme.colorScheme.error,
                      onPressed: onDeleteTap,
                      tooltip: 'Delete',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    Color? color,
    VoidCallback? onPressed,
    String? tooltip,
  }) {
    final theme = Theme.of(context);
    return IconButton(
      icon: Icon(icon, size: 22),
      color: color ?? theme.colorScheme.onSurface.withValues(alpha: 0.6),
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
    );
  }
}
