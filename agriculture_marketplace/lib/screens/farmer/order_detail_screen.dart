import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/orders_provider.dart';
import '../../models/order_model.dart';
import '../../theme/theme.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final ordersProv = context.watch<OrdersProvider>();
    final theme = Theme.of(context);
    final status = order.status;

    return Scaffold(
      appBar: AppBar(title: Text(order.orderNumber), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            _buildSectionCard(theme, 'Order Summary', Icons.receipt_long, [
              _InfoRow(label: 'Order Number', value: order.orderNumber),
              _InfoRow(label: 'Date', value: order.formattedDateTime),
              _InfoRow(
                label: 'Status',
                value: order.statusDisplay,
                isStatus: true,
                status: status,
              ),
              _InfoRow(
                label: 'Total',
                value: '\$${order.total.toStringAsFixed(2)}',
                isPrice: true,
              ),
            ]),
            const SizedBox(height: AppSpacing.md),

            // Items Card
            _buildSectionCard(
              theme,
              'Items (${order.totalItems})',
              Icons.shopping_bag_outlined,
              [
                if (order.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: Text('No items'),
                  )
                else
                  ...order.items.map((item) => _ItemRow(item: item)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Timeline Card
            _buildSectionCard(theme, 'Order Timeline', Icons.timeline, [
              _TimelineItem(
                icon: Icons.shopping_cart_checkout,
                label: 'Order Placed',
                time: order.formattedDateTime,
                isCompleted: true,
              ),
              if (order.paidAt != null)
                _TimelineItem(
                  icon: Icons.payment,
                  label: 'Payment Received',
                  time: _formatDate(order.paidAt!),
                  isCompleted: true,
                ),
              _TimelineItem(
                icon: Icons.update,
                label: 'Last Updated',
                time: order.updatedAt != null
                    ? _formatDate(order.updatedAt!)
                    : '-',
                isCompleted: true,
              ),
            ]),
            const SizedBox(height: AppSpacing.lg),

            // Action Buttons
            _buildActionButtons(context, ordersProv, status),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildSectionCard(
    ThemeData theme,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    OrdersProvider ordersProv,
    String status,
  ) {
    final s = status.toLowerCase();
    final isPending = s.contains('pending') || s.contains('await');
    final isAccepted = s == 'accepted' || s == 'paid';
    final isProcessing = s == 'processing';
    final isShipped = s == 'shipped';
    final isFinal = s == 'delivered' || s == 'declined' || s == 'cancelled';

    if (isFinal) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isPending) ...[
          FilledButton.icon(
            onPressed: () => _updateStatus(context, ordersProv, 'Accepted'),
            icon: const Icon(Icons.check),
            label: const Text('Accept Order'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => _updateStatus(context, ordersProv, 'Declined'),
            icon: const Icon(Icons.close, color: Colors.red),
            label: const Text(
              'Decline Order',
              style: TextStyle(color: Colors.red),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
        if (isAccepted) ...[
          FilledButton.icon(
            onPressed: () => _updateStatus(context, ordersProv, 'Processing'),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Mark as Processing'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
        if (isProcessing) ...[
          FilledButton.icon(
            onPressed: () => _updateStatus(context, ordersProv, 'Shipped'),
            icon: const Icon(Icons.local_shipping_outlined),
            label: const Text('Mark as Shipped'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.amber[700],
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
        if (isShipped) ...[
          FilledButton.icon(
            onPressed: () => _updateStatus(context, ordersProv, 'Delivered'),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Mark as Delivered'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _updateStatus(
    BuildContext context,
    OrdersProvider ordersProv,
    String newStatus,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('$newStatus Order?'),
        content: Text(
          'Are you sure you want to mark this order as "$newStatus"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ordersProv.updateOrderStatus(order.id, newStatus);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isStatus;
  final bool isPrice;
  final String? status;

  const _InfoRow({
    required this.label,
    required this.value,
    this.isStatus = false,
    this.isPrice = false,
    this.status,
  });

  Color _getStatusColor(String? s) {
    switch ((s ?? '').toLowerCase()) {
      case 'pending':
      case 'awaiting_payment':
        return Colors.orange;
      case 'accepted':
      case 'paid':
        return Colors.blue;
      case 'processing':
        return Colors.teal;
      case 'shipped':
        return Colors.amber[700]!;
      case 'delivered':
        return Colors.green;
      case 'declined':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          if (isStatus)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _getStatusColor(status).withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                value,
                style: TextStyle(
                  color: _getStatusColor(status),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isPrice ? AppColors.priceTag : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderItem item;

  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '\$${item.price.toStringAsFixed(2)} x ${item.quantity}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${(item.price * item.quantity).toStringAsFixed(2)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.priceTag,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;
  final bool isCompleted;

  const _TimelineItem({
    required this.icon,
    required this.label,
    required this.time,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isCompleted ? Colors.green : Colors.grey;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  time,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          if (isCompleted) Icon(Icons.check_circle, size: 16, color: color),
        ],
      ),
    );
  }
}
