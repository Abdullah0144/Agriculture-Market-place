import 'dart:math';

/// Result of a mock payment attempt
class PaymentResult {
  final bool success;
  final String? paymentId;
  final String? errorMessage;
  final String paymentMethod;

  PaymentResult({
    required this.success,
    this.paymentId,
    this.errorMessage,
    required this.paymentMethod,
  });
}

/// Mock payment service for simulating payment processing
/// This is for demo/semester project purposes - no real payments are processed
class MockPaymentService {
  // Test card numbers (mimics Stripe's test card convention)
  static const String testCardSuccess = '4242424242424242';
  static const String testCardDecline = '4000000000000002';
  static const String testCardInsufficientFunds = '4000000000009995';
  static const String testCardExpired = '4000000000000069';

  /// Process a mock card payment
  ///
  /// Test card numbers:
  /// - 4242 4242 4242 4242 - Success
  /// - 4000 0000 0000 0002 - Card declined
  /// - 4000 0000 0000 9995 - Insufficient funds
  /// - 4000 0000 0000 0069 - Expired card
  Future<PaymentResult> processCardPayment({
    required double amount,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required String cardHolderName,
  }) async {
    // Simulate network delay (2-3 seconds)
    await Future.delayed(Duration(milliseconds: 2000 + Random().nextInt(1000)));

    // Clean card number (remove spaces and dashes)
    final cleanCardNumber = cardNumber.replaceAll(RegExp(r'[\s-]'), '');

    // Check for test card scenarios
    switch (cleanCardNumber) {
      case testCardDecline:
        return PaymentResult(
          success: false,
          errorMessage: 'Your card was declined. Please try another card.',
          paymentMethod: 'card',
        );
      case testCardInsufficientFunds:
        return PaymentResult(
          success: false,
          errorMessage: 'Insufficient funds. Please try another card.',
          paymentMethod: 'card',
        );
      case testCardExpired:
        return PaymentResult(
          success: false,
          errorMessage: 'Your card has expired. Please use a valid card.',
          paymentMethod: 'card',
        );
      default:
        // All other valid-looking cards succeed
        return PaymentResult(
          success: true,
          paymentId: _generatePaymentId(),
          paymentMethod: 'card',
        );
    }
  }

  /// Process Cash on Delivery - always succeeds but creates pending order
  Future<PaymentResult> processCashOnDelivery() async {
    // Simulate brief delay
    await Future.delayed(const Duration(milliseconds: 500));

    return PaymentResult(
      success: true,
      paymentId: _generatePaymentId(prefix: 'COD'),
      paymentMethod: 'cash_on_delivery',
    );
  }

  /// Process Mobile Money payment
  Future<PaymentResult> processMobileMoney({
    required String phoneNumber,
    required double amount,
  }) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 2000 + Random().nextInt(1000)));

    // For demo: fail if phone number starts with 0000
    if (phoneNumber.startsWith('0000')) {
      return PaymentResult(
        success: false,
        errorMessage: 'Mobile money transaction failed. Please try again.',
        paymentMethod: 'mobile_money',
      );
    }

    return PaymentResult(
      success: true,
      paymentId: _generatePaymentId(prefix: 'MM'),
      paymentMethod: 'mobile_money',
    );
  }

  /// Generate a mock payment ID
  String _generatePaymentId({String prefix = 'PAY'}) {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomSuffix = random.nextInt(999999).toString().padLeft(6, '0');
    return '${prefix}_${timestamp}_$randomSuffix';
  }

  /// Validate card number using Luhn algorithm (basic validation)
  static bool isValidCardNumber(String cardNumber) {
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[\s-]'), '');

    if (cleanNumber.length < 13 || cleanNumber.length > 19) {
      return false;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(cleanNumber)) {
      return false;
    }

    // Luhn algorithm
    int sum = 0;
    bool alternate = false;

    for (int i = cleanNumber.length - 1; i >= 0; i--) {
      int digit = int.parse(cleanNumber[i]);

      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit -= 9;
        }
      }

      sum += digit;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }

  /// Validate expiry date (MM/YY format)
  static bool isValidExpiryDate(String expiry) {
    final parts = expiry.split('/');
    if (parts.length != 2) return false;

    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);

    if (month == null || year == null) return false;
    if (month < 1 || month > 12) return false;

    final now = DateTime.now();
    final currentYear = now.year % 100; // Get last 2 digits
    final currentMonth = now.month;

    if (year < currentYear) return false;
    if (year == currentYear && month < currentMonth) return false;

    return true;
  }

  /// Validate CVV (3 or 4 digits)
  static bool isValidCvv(String cvv) {
    return RegExp(r'^[0-9]{3,4}$').hasMatch(cvv);
  }

  /// Format card number with spaces (e.g., 4242 4242 4242 4242)
  static String formatCardNumber(String cardNumber) {
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[\s-]'), '');
    final buffer = StringBuffer();

    for (int i = 0; i < cleanNumber.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleanNumber[i]);
    }

    return buffer.toString();
  }
}
