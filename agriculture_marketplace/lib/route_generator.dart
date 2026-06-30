import 'package:flutter/material.dart';

// Import all screens
import 'screens/splash_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/farmer/farmer_home.dart';
import 'screens/customer/customer_home.dart';
import 'screens/farmer/post_crop_screen.dart';
import 'screens/farmer/edit_crop_screen.dart';
import 'screens/customer/crop_detail_screen.dart';
import 'screens/common/settings_screen.dart';
import 'screens/customer/wishlist_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart';
import 'screens/customer/payment_screen.dart';
import 'screens/customer/order_confirmation_screen.dart';
import 'screens/common/profile_screen.dart';
import 'screens/common/terms_screen.dart';
import 'screens/common/privacy_screen.dart';
import 'screens/common/help_center_screen.dart';
import 'screens/customer/order_history_screen.dart';
import 'screens/customer/order_detail_screen.dart';
import 'screens/common/chat_list_screen.dart';
import 'screens/dev/migration_screen.dart';
import 'models/order_model.dart';

/// Centralized route generator for the application
class RouteGenerator {
  // Route Constants
  static const String splash = '/splash';
  static const String roleSelection = '/role';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String farmerHome = '/farmerHome';
  static const String customerHome = '/customerHome';
  static const String postCrop = '/postCrop';
  static const String editCrop = '/editCrop';
  static const String cropDetail = '/cropDetail';
  static const String settings = '/settings';
  static const String wishlist = '/wishlist';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String payment = '/payment';
  static const String orderConfirmation = '/order_confirmation';
  static const String profile = '/profile';
  static const String terms = '/terms';
  static const String privacy = '/privacy';
  static const String help = '/help';
  static const String orders = '/orders';
  static const String orderDetail = '/order_detail';
  static const String messages = '/messages';
  static const String devMigrate = '/dev/migrate';

  /// Generate routes based on settings
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    // Helper for simple routes
    MaterialPageRoute simpleRoute(Widget page) {
      return MaterialPageRoute(builder: (_) => page, settings: routeSettings);
    }

    switch (routeSettings.name) {
      case splash:
        return simpleRoute(const SplashScreen());
      case roleSelection:
        return simpleRoute(const RoleSelectionScreen());
      case login:
        return simpleRoute(const LoginScreen());
      case signup:
        return simpleRoute(const SignupScreen());
      case farmerHome:
        return simpleRoute(const FarmerHome());
      case customerHome:
        return simpleRoute(const CustomerHome());
      case postCrop:
        return simpleRoute(const PostCropScreen());
      case editCrop:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return simpleRoute(EditCropScreen(crop: args?['crop'] ?? {}));
      case cropDetail:
        return simpleRoute(const CropDetailScreen());
      case settings:
        return simpleRoute(const SettingsScreen());
      case wishlist:
        return simpleRoute(const WishlistScreen());
      case cart:
        return simpleRoute(const CartScreen());
      case checkout:
        return simpleRoute(const CheckoutScreen());
      case payment:
        return simpleRoute(const PaymentScreen());
      case orderConfirmation:
        return simpleRoute(const OrderConfirmationScreen());
      case profile:
        return simpleRoute(const ProfileScreen());
      case terms:
        return simpleRoute(const TermsScreen());
      case privacy:
        return simpleRoute(const PrivacyScreen());
      case help:
        return simpleRoute(const HelpCenterScreen());
      case orders:
        return simpleRoute(const OrderHistoryScreen());
      case orderDetail:
        final order = routeSettings.arguments as OrderModel;
        return simpleRoute(OrderDetailScreen(order: order));
      case messages:
        return simpleRoute(const ChatListScreen());
      case devMigrate:
        return simpleRoute(const MigrationScreen());
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) {
        return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: const Center(child: Text('Page not found')),
        );
      },
    );
  }
}
