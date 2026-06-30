import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/orders_provider.dart';
import '../../models/order_model.dart';
import '../../widgets/empty_state.dart';
import '../../theme/theme.dart';
import 'order_detail_screen.dart';

class FarmerOrdersScreen extends StatefulWidget {
  const FarmerOrdersScreen({super.key});

  @override
  State<FarmerOrdersScreen> createState() => _FarmerOrdersScreenState();
}

class _FarmerOrdersScreenState extends State<FarmerOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Refresh orders when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ordersProvider = context.read<OrdersProvider>();
      // Ensure role is set and refresh
      ordersProvider.setUserRole('Farmer');
      ordersProvider.refresh();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersProvider = context.watch<OrdersProvider>();
    final allOrders = ordersProvider.orders;
    final theme = Theme.of(context);

    // Filter orders by status
    final pendingOrders = allOrders
        .where(
          (o) =>
              ['pending', 'awaiting_payment'].contains(o.status.toLowerCase()),
        )
        .toList();
    final activeOrders = allOrders
        .where(
          (o) => [
            'accepted',
            'processing',
            'paid',
            'shipped',
          ].contains(o.status.toLowerCase()),
        )
        .toList();
    final completedOrders = allOrders
        .where((o) => o.status.toLowerCase() == 'delivered')
        .toList();
    final cancelledOrders = allOrders
        .where(
          (o) => ['cancelled', 'declined'].contains(o.status.toLowerCase()),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pending'),
                  if (pendingOrders.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _buildBadge(pendingOrders.length, Colors.orange),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Active'),
                  if (activeOrders.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _buildBadge(activeOrders.length, Colors.blue),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Completed'),
                  if (completedOrders.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _buildBadge(completedOrders.length, Colors.green),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Cancelled'),
                  if (cancelledOrders.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    _buildBadge(cancelledOrders.length, Colors.red),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrderList(pendingOrders, ordersProvider, theme, 'pending'),
          _buildOrderList(activeOrders, ordersProvider, theme, 'active'),
          _buildOrderList(completedOrders, ordersProvider, theme, 'completed'),
          _buildOrderList(cancelledOrders, ordersProvider, theme, 'cancelled'),
        ],
      ),
    );
  }

  Widget _buildBadge(int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildOrderList(
    List<OrderModel> orders,
    OrdersProvider provider,
    ThemeData theme,
    String type,
  ) {
    if (orders.isEmpty) {
      String message;
      IconData icon;
      switch (type) {
        case 'pending':
          message = 'No pending orders';
          icon = Icons.hourglass_empty;
          break;
        case 'active':
          message = 'No active orders';
          icon = Icons.local_shipping_outlined;
          break;
        case 'completed':
          message = 'No completed orders yet';
          icon = Icons.check_circle_outline;
          break;
        case 'cancelled':
          message = 'No cancelled orders';
          icon = Icons.cancel_outlined;
          break;
        default:
          message = 'No orders';
          icon = Icons.receipt_long_outlined;
      }
      return EmptyState(
        icon: icon,
        title: message,
        subtitle: 'Orders will appear here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _OrderCard(
          order: order,
          onStatusUpdate: (newStatus) async {
            final confirmed = await _showConfirmDialog(
              context,
              'Update Status',
              'Change order status to "$newStatus"?',
            );
            if (confirmed) {
              await provider.updateOrderStatus(order.id, newStatus);
            }
          },
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrderDetailScreen(order: order),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _showConfirmDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Confirm'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final Function(String) onStatusUpdate;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.onStatusUpdate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusInfo = _getStatusInfo(order.status);

    // Get item summary
    final itemsSummary = order.items.isNotEmpty
        ? order.items.map((i) => '${i.title} x${i.quantity}').join(', ')
        : 'No items';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order number and status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        order.orderNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  _StatusChip(
                    status: order.statusDisplay,
                    color: statusInfo.color,
                    icon: statusInfo.icon,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Date
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order.formattedDateTime,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Items summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Items (${order.totalItems})',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      itemsSummary,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Footer: Total and actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      Text(
                        '\$${order.total.toStringAsFixed(2)}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.priceTag,
                        ),
                      ),
                    ],
                  ),
                  _buildActionButtons(context, order.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, String status) {
    final s = status.toLowerCase();
    final actions = <Widget>[];

    if (s == 'pending' || s == 'awaiting_payment') {
      actions.add(
        _ActionButton(
          label: 'Accept',
          icon: Icons.check,
          color: Colors.green,
          onTap: () => onStatusUpdate('Accepted'),
        ),
      );
      actions.add(const SizedBox(width: 8));
      actions.add(
        _ActionButton(
          label: 'Decline',
          icon: Icons.close,
          color: Colors.red,
          onTap: () => onStatusUpdate('Declined'),
        ),
      );
    } else if (s == 'accepted' || s == 'paid') {
      actions.add(
        _ActionButton(
          label: 'Processing',
          icon: Icons.inventory_2_outlined,
          color: Colors.teal,
          onTap: () => onStatusUpdate('Processing'),
        ),
      );
    } else if (s == 'processing') {
      actions.add(
        _ActionButton(
          label: 'Ship',
          icon: Icons.local_shipping_outlined,
          color: Colors.amber[700]!,
          onTap: () => onStatusUpdate('Shipped'),
        ),
      );
    } else if (s == 'shipped') {
      actions.add(
        _ActionButton(
          label: 'Delivered',
          icon: Icons.check_circle_outline,
          color: Colors.green,
          onTap: () => onStatusUpdate('Delivered'),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(children: actions);
  }

  _StatusInfo _getStatusInfo(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'awaiting_payment':
        return _StatusInfo(Colors.orange, Icons.hourglass_empty);
      case 'accepted':
      case 'paid':
        return _StatusInfo(Colors.blue, Icons.thumb_up_outlined);
      case 'processing':
        return _StatusInfo(Colors.teal, Icons.inventory_2_outlined);
      case 'shipped':
        return _StatusInfo(Colors.amber[700]!, Icons.local_shipping_outlined);
      case 'delivered':
        return _StatusInfo(Colors.green, Icons.check_circle);
      case 'declined':
      case 'cancelled':
        return _StatusInfo(Colors.red, Icons.cancel_outlined);
      default:
        return _StatusInfo(Colors.grey, Icons.help_outline);
    }
  }
}

class _StatusInfo {
  final Color color;
  final IconData icon;
  _StatusInfo(this.color, this.icon);
}

class _StatusChip extends StatelessWidget {
  final String status;
  final Color color;
  final IconData icon;

  const _StatusChip({
    required this.status,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
