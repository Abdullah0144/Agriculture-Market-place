import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../services/mock_payment_service.dart';
import '../../widgets/top_appbar.dart';
import '../../widgets/primary_button.dart';
import '../../theme/theme.dart';
import '../../route_generator.dart';

/// Payment method options
enum PaymentMethod { card, cashOnDelivery, mobileMoney }

/// Arguments passed to PaymentScreen from CheckoutScreen
class PaymentScreenArgs {
  final String deliveryName;
  final String deliveryAddress;

  PaymentScreenArgs({
    required this.deliveryName,
    required this.deliveryAddress,
  });
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _cardFormKey = GlobalKey<FormState>();
  final _mobileMoneyFormKey = GlobalKey<FormState>();
  final _paymentService = MockPaymentService();

  // Payment method selection
  PaymentMethod _selectedMethod = PaymentMethod.card;

  // Card form fields
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _cardHolderController = TextEditingController();

  // Mobile money field
  final _phoneController = TextEditingController();

  // Processing state
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    // Validate form if card or mobile money
    if (_selectedMethod == PaymentMethod.card) {
      if (!(_cardFormKey.currentState?.validate() ?? false)) return;
    } else if (_selectedMethod == PaymentMethod.mobileMoney) {
      if (!(_mobileMoneyFormKey.currentState?.validate() ?? false)) return;
    }

    final cart = context.read<CartProvider>();

    // Check if cart is empty
    if (cart.itemCount == 0) {
      setState(() {
        _errorMessage = 'Your cart is empty. Please add items before checkout.';
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    final orders = context.read<OrdersProvider>();
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final args =
        ModalRoute.of(context)?.settings.arguments as PaymentScreenArgs?;

    try {
      PaymentResult result;

      // Process payment based on selected method
      switch (_selectedMethod) {
        case PaymentMethod.card:
          result = await _paymentService.processCardPayment(
            amount: cart.totalAmount,
            cardNumber: _cardNumberController.text,
            expiryDate: _expiryController.text,
            cvv: _cvvController.text,
            cardHolderName: _cardHolderController.text,
          );
          break;
        case PaymentMethod.cashOnDelivery:
          result = await _paymentService.processCashOnDelivery();
          break;
        case PaymentMethod.mobileMoney:
          result = await _paymentService.processMobileMoney(
            phoneNumber: _phoneController.text,
            amount: cart.totalAmount,
          );
          break;
      }

      if (!result.success) {
        if (!mounted) return;
        setState(() {
          _isProcessing = false;
          _errorMessage =
              result.errorMessage ?? 'Payment failed. Please try again.';
        });
        return;
      }

      // Payment successful - create order
      final orderItems = cart.items.values.map((item) {
        return {
          'product_id': item['product_id'] ?? item['id'],
          'title': item['title']?.toString() ?? 'Unknown Item',
          'price': (item['price'] as num?)?.toDouble() ?? 0.0,
          'quantity': (item['quantity'] as num?)?.toInt() ?? 1,
          'delivery_name': args?.deliveryName ?? '',
          'delivery_address': args?.deliveryAddress ?? '',
        };
      }).toList();

      // Create order with payment info
      final order = await orders.createOrder(
        items: orderItems,
        total: cart.totalAmount,
        currency: 'usd',
      );

      // Update order status based on payment method
      try {
        if (_selectedMethod == PaymentMethod.cashOnDelivery) {
          // COD orders are pending payment until delivery
          await orders.updateOrderStatus(
            order.id,
            'awaiting_payment',
            paymentId: result.paymentId,
          );
        } else {
          // Card and mobile money are immediately paid
          await orders.updateOrderStatus(
            order.id,
            'paid',
            paymentId: result.paymentId,
          );
        }
      } catch (statusError) {
        // Order was created, status update failed - non-critical
        debugPrint('Failed to update order status: $statusError');
      }

      // Clear cart after successful order
      try {
        await cart.clear();
      } catch (clearError) {
        debugPrint('Failed to clear cart: $clearError');
      }

      if (!mounted) return;

      // Navigate to confirmation with payment details
      navigator.pushReplacementNamed(
        RouteGenerator.orderConfirmation,
        arguments: {
          'paymentMethod': result.paymentMethod,
          'paymentId': result.paymentId,
          'isCod': _selectedMethod == PaymentMethod.cashOnDelivery,
          'orderId': order.id,
        },
      );
    } catch (e) {
      if (!mounted) return;

      final errorMsg = e.toString().replaceAll('Exception: ', '');
      setState(() {
        _isProcessing = false;
        _errorMessage = errorMsg;
      });

      // Show a snackbar for visibility
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: Theme.of(context).colorScheme.error,
          action: SnackBarAction(
            label: 'Dismiss',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const TopAppBar(title: 'Payment'),
      body: _isProcessing
          ? _buildProcessingView(theme)
          : _buildPaymentForm(cart, theme),
    );
  }

  Widget _buildProcessingView(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          AppSpacing.verticalGapXl,
          Text(
            'Processing Payment...',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          AppSpacing.verticalGapSm,
          Text(
            'Please wait while we process your payment',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentForm(CartProvider cart, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Order Summary
          _buildOrderSummary(cart, theme),
          AppSpacing.verticalGapXl,

          // Payment Method Selection
          _buildPaymentMethodSelector(theme),
          AppSpacing.verticalGapXl,

          // Payment Form based on selected method
          if (_selectedMethod == PaymentMethod.card) _buildCardForm(theme),
          if (_selectedMethod == PaymentMethod.mobileMoney)
            _buildMobileMoneyForm(theme),
          if (_selectedMethod == PaymentMethod.cashOnDelivery)
            _buildCodInfo(theme),

          // Error message
          if (_errorMessage != null) ...[
            AppSpacing.verticalGapMd,
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: theme.colorScheme.error),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: theme.colorScheme.error),
                  AppSpacing.horizontalGapMd,
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                ],
              ),
            ),
          ],

          AppSpacing.verticalGapXxl,

          // Pay Button
          PrimaryButton(
            text: _selectedMethod == PaymentMethod.cashOnDelivery
                ? 'Place Order'
                : 'Pay \$${cart.totalAmount.toStringAsFixed(2)}',
            onPressed: cart.itemCount == 0 ? null : _processPayment,
          ),

          AppSpacing.verticalGapMd,

          // Demo notice
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                AppSpacing.horizontalGapMd,
                Expanded(
                  child: Text(
                    'Demo Mode: No real payment will be processed.\nUse card 4242 4242 4242 4242 for success.',
                    style: TextStyle(color: Colors.blue[700], fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cart, ThemeData theme) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            AppSpacing.verticalGapMd,
            ...cart.items.values.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item['title']} x${item['quantity']}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '\$${((item['price'] ?? 0) * (item['quantity'] ?? 1)).toStringAsFixed(2)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${cart.totalAmount.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.priceTag,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        AppSpacing.verticalGapMd,
        _buildPaymentOption(
          theme,
          PaymentMethod.card,
          'Credit/Debit Card',
          Icons.credit_card,
        ),
        AppSpacing.verticalGapSm,
        _buildPaymentOption(
          theme,
          PaymentMethod.mobileMoney,
          'Mobile Money',
          Icons.phone_android,
        ),
        AppSpacing.verticalGapSm,
        _buildPaymentOption(
          theme,
          PaymentMethod.cashOnDelivery,
          'Cash on Delivery',
          Icons.money,
        ),
      ],
    );
  }

  Widget _buildPaymentOption(
    ThemeData theme,
    PaymentMethod method,
    String label,
    IconData icon,
  ) {
    final isSelected = _selectedMethod == method;

    return InkWell(
      onTap: () => setState(() => _selectedMethod = method),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.05)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            AppSpacing.horizontalGapMd,
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? theme.colorScheme.primary : null,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: theme.colorScheme.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildCardForm(ThemeData theme) {
    return Form(
      key: _cardFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Card Details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          AppSpacing.verticalGapMd,
          TextFormField(
            controller: _cardNumberController,
            decoration: const InputDecoration(
              labelText: 'Card Number',
              hintText: '4242 4242 4242 4242',
              prefixIcon: Icon(Icons.credit_card),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _CardNumberFormatter(),
              LengthLimitingTextInputFormatter(19), // 16 digits + 3 spaces
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter card number';
              }
              if (!MockPaymentService.isValidCardNumber(value)) {
                return 'Invalid card number';
              }
              return null;
            },
          ),
          AppSpacing.verticalGapMd,
          TextFormField(
            controller: _cardHolderController,
            decoration: const InputDecoration(
              labelText: 'Card Holder Name',
              hintText: 'John Doe',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.words,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter card holder name';
              }
              return null;
            },
          ),
          AppSpacing.verticalGapMd,
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  decoration: const InputDecoration(
                    labelText: 'Expiry Date',
                    hintText: 'MM/YY',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _ExpiryDateFormatter(),
                    LengthLimitingTextInputFormatter(5), // MM/YY
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    if (!MockPaymentService.isValidExpiryDate(value)) {
                      return 'Invalid date';
                    }
                    return null;
                  },
                ),
              ),
              AppSpacing.horizontalGapMd,
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  decoration: const InputDecoration(
                    labelText: 'CVV',
                    hintText: '123',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    if (!MockPaymentService.isValidCvv(value)) {
                      return 'Invalid CVV';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          AppSpacing.verticalGapMd,
          // Test cards info
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Test Cards:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '✓ 4242 4242 4242 4242 - Success\n'
                  '✗ 4000 0000 0000 0002 - Declined\n'
                  '✗ 4000 0000 0000 9995 - Insufficient funds',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileMoneyForm(ThemeData theme) {
    return Form(
      key: _mobileMoneyFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mobile Money Details',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          AppSpacing.verticalGapMd,
          TextFormField(
            controller: _phoneController,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+1 234 567 8900',
              prefixIcon: Icon(Icons.phone),
            ),
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter phone number';
              }
              if (value.replaceAll(RegExp(r'[\s\-\+\(\)]'), '').length < 10) {
                return 'Invalid phone number';
              }
              return null;
            },
          ),
          AppSpacing.verticalGapMd,
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Text(
              'A payment prompt will be sent to this number.\n'
              'For demo: Use 0000... to simulate failure.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodInfo(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.green[700]),
              AppSpacing.horizontalGapMd,
              Text(
                'Cash on Delivery',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ],
          ),
          AppSpacing.verticalGapMd,
          Text(
            'Pay when your order is delivered. Please have the exact amount ready.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.green[800],
            ),
          ),
          AppSpacing.verticalGapSm,
          Text(
            '• No upfront payment required\n'
            '• Pay in cash upon delivery\n'
            '• Order can be cancelled before dispatch',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.green[700],
            ),
          ),
        ],
      ),
    );
  }
}

/// Formatter for card number input (adds spaces every 4 digits)
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Formatter for expiry date input (MM/YY)
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');
    final buffer = StringBuffer();

    for (int i = 0; i < text.length && i < 4; i++) {
      if (i == 2) {
        buffer.write('/');
      }
      buffer.write(text[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
