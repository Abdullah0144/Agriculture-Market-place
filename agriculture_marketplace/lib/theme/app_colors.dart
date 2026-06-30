import 'package:flutter/material.dart';

/// Centralized color palette for the Agriculture Marketplace app.
/// All colors are derived from a professional green agriculture theme.
class AppColors {
  AppColors._();

  // ============ Primary Palette ============
  /// Main brand green - professional, not too bright
  static const Color primary = Color(0xFF2E7D32);

  /// Lighter variant for surfaces and highlights
  static const Color primaryLight = Color(0xFF4CAF50);

  /// Darker variant for emphasis
  static const Color primaryDark = Color(0xFF1B5E20);

  /// Very subtle green tint for backgrounds
  static const Color primarySurface = Color(0xFFF1F8E9);

  // ============ Neutral Palette ============
  /// Pure white for cards and elevated surfaces
  static const Color surface = Color(0xFFFFFFFF);

  /// Off-white background - softer on the eyes
  static const Color background = Color(0xFFFAFAFA);

  /// Subtle border color
  static const Color border = Color(0xFFE0E0E0);

  /// Divider color - very light
  static const Color divider = Color(0xFFEEEEEE);

  // ============ Text Colors ============
  /// Primary text - near black for readability
  static const Color textPrimary = Color(0xFF1A1A1A);

  /// Secondary text - for subtitles and descriptions
  static const Color textSecondary = Color(0xFF616161);

  /// Tertiary text - for hints and disabled states
  static const Color textTertiary = Color(0xFF9E9E9E);

  /// Text on primary color surfaces
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ============ Semantic Colors ============
  /// Success state - harmonious green
  static const Color success = Color(0xFF43A047);

  /// Error state - softer red, not harsh
  static const Color error = Color(0xFFD32F2F);

  /// Warning state - warm amber
  static const Color warning = Color(0xFFF9A825);

  /// Info state - calm blue
  static const Color info = Color(0xFF1976D2);

  // ============ Accent Colors ============
  /// Cart/notification badge - coral accent
  static const Color badge = Color(0xFFE57373);

  /// Favorite icon - warm coral
  static const Color favorite = Color(0xFFEF5350);

  /// Price highlight - slightly darker green
  static const Color priceTag = Color(0xFF388E3C);

  // ============ Dark Theme Colors ============
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF2C2C2C);
  static const Color darkBorder = Color(0xFF3D3D3D);
  static const Color darkTextPrimary = Color(0xFFF5F5F5);
  static const Color darkTextSecondary = Color(0xFFB0B0B0);

  // ============ Gradients (Subtle only) ============
  /// Subtle header gradient - very minimal
  static const LinearGradient subtleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF388E3C)],
  );
}
