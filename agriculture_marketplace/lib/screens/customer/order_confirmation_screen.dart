import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/theme.dart';
import '../../route_generator.dart';
import '../../widgets/primary_button.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final isFarmer = auth.role == 'Farmer';
    final homeRoute = isFarmer
        ? RouteGenerator.farmerHome
        : RouteGenerator.customerHome;
    final theme = Theme.of(context);

    // Get payment arguments if available
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final paymentMethod = args?['paymentMethod'] as String?;
    final paymentId = args?['paymentId'] as String?;
    final isCod = args?['isCod'] as bool? ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmed'),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 80,
                ),
              ),
              AppSpacing.verticalGapXl,
              Text(
                isCod ? 'Order Placed!' : 'Payment Successful!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.verticalGapMd,
              Text(
                isCod
                    ? 'Your order has been placed successfully.\nPay when your order is delivered.'
                    : 'Thank you for your purchase!\nYour order has been received and is being processed.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),

              // Payment details card
              if (paymentId != null) ...[
                AppSpacing.verticalGapXl,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Details',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppSpacing.verticalGapSm,
                      _buildDetailRow(
                        theme,
                        'Payment Method',
                        _formatPaymentMethod(paymentMethod),
                      ),
                      AppSpacing.verticalGapXs,
                      _buildDetailRow(
                        theme,
                        'Transaction ID',
                        _maskPaymentId(paymentId),
                        isMonospace: true,
                      ),
                      AppSpacing.verticalGapXs,
                      _buildDetailRow(
                        theme,
                        'Status',
                        isCod ? 'Awaiting Payment' : 'Paid',
                        statusColor: isCod ? Colors.orange : Colors.green,
                      ),
                    ],
                  ),
                ),
              ],

              AppSpacing.verticalGapXxl,
              PrimaryButton(
                text: 'View My Orders',
                onPressed: () =>
                    Navigator.pushNamed(context, RouteGenerator.orders),
              ),
              AppSpacing.verticalGapMd,
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    homeRoute,
                    (r) => false,
                  ),
                  child: const Text('Continue Shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    ThemeData theme,
    String label,
    String value, {
    bool isMonospace = false,
    Color? statusColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        statusColor != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : Flexible(
                child: Text(
                  value,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFamily: isMonospace ? 'monospace' : null,
                  ),
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
      ],
    );
  }

  String _formatPaymentMethod(String? method) {
    switch (method) {
      case 'card':
        return 'Credit/Debit Card';
      case 'cash_on_delivery':
        return 'Cash on Delivery';
      case 'mobile_money':
        return 'Mobile Money';
      default:
        return 'Unknown';
    }
  }

  String _maskPaymentId(String? id) {
    if (id == null || id.isEmpty) return 'N/A';
    if (id.length <= 8) return id;
    // Show first 4 and last 4 characters with dots in between
    return '${id.substring(0, 4)}...${id.substring(id.length - 4)}';
  }
}
