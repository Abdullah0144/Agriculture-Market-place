import 'package:flutter/material.dart';

/// Consistent spacing system for the app.
/// Uses 4px base unit for a harmonious layout rhythm.
class AppSpacing {
  AppSpacing._();

  // ============ Base Units ============
  /// 4px - Extra small spacing
  static const double xs = 4.0;

  /// 8px - Small spacing
  static const double sm = 8.0;

  /// 12px - Medium-small spacing
  static const double md = 12.0;

  /// 16px - Medium spacing (default)
  static const double lg = 16.0;

  /// 20px - Medium-large spacing
  static const double xl = 20.0;

  /// 24px - Large spacing
  static const double xxl = 24.0;

  /// 32px - Extra large spacing
  static const double xxxl = 32.0;

  /// 48px - Section spacing
  static const double section = 48.0;

  // ============ Screen Padding ============
  /// Standard horizontal screen padding
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: lg);

  /// Full screen padding with vertical
  static const EdgeInsets screenPaddingAll = EdgeInsets.all(lg);

  /// Card internal padding
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  /// List item padding
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  // ============ Border Radius ============
  /// Small radius for chips and small elements
  static const double radiusSm = 8.0;

  /// Medium radius for cards and buttons
  static const double radiusMd = 12.0;

  /// Large radius for modals and bottom sheets
  static const double radiusLg = 16.0;

  /// Extra large radius for image containers
  static const double radiusXl = 20.0;

  /// Full round for avatars and badges
  static const double radiusFull = 100.0;

  // ============ BorderRadius Presets ============
  static BorderRadius get borderRadiusSm => BorderRadius.circular(radiusSm);
  static BorderRadius get borderRadiusMd => BorderRadius.circular(radiusMd);
  static BorderRadius get borderRadiusLg => BorderRadius.circular(radiusLg);
  static BorderRadius get borderRadiusXl => BorderRadius.circular(radiusXl);

  // ============ Elevation ============
  /// No elevation - flat surface
  static const double elevationNone = 0.0;

  /// Subtle elevation for cards
  static const double elevationSm = 1.0;

  /// Medium elevation for floating elements
  static const double elevationMd = 2.0;

  /// High elevation for modals
  static const double elevationLg = 4.0;

  // ============ Icon Sizes ============
  /// Small icon
  static const double iconSm = 16.0;

  /// Medium icon (default)
  static const double iconMd = 20.0;

  /// Large icon
  static const double iconLg = 24.0;

  /// Extra large icon
  static const double iconXl = 32.0;

  // ============ Component Heights ============
  /// Standard button height
  static const double buttonHeight = 52.0;

  /// Compact button height
  static const double buttonHeightSm = 40.0;

  /// Input field height
  static const double inputHeight = 56.0;

  /// App bar height
  static const double appBarHeight = 64.0;

  /// Bottom nav height
  static const double bottomNavHeight = 80.0;

  // ============ Image Sizes ============
  /// Thumbnail size
  static const double thumbnailSm = 48.0;

  /// Medium thumbnail
  static const double thumbnailMd = 80.0;

  /// Large thumbnail
  static const double thumbnailLg = 120.0;

  /// Hero image height
  static const double heroHeight = 240.0;

  // ============ Gap Widgets ============
  /// Vertical gap - extra small
  static const SizedBox verticalGapXs = SizedBox(height: xs);

  /// Vertical gap - small
  static const SizedBox verticalGapSm = SizedBox(height: sm);

  /// Vertical gap - medium
  static const SizedBox verticalGapMd = SizedBox(height: md);

  /// Vertical gap - large
  static const SizedBox verticalGapLg = SizedBox(height: lg);

  /// Vertical gap - extra large
  static const SizedBox verticalGapXl = SizedBox(height: xl);

  /// Vertical gap - section
  static const SizedBox verticalGapXxl = SizedBox(height: xxl);

  /// Horizontal gap - extra small
  static const SizedBox horizontalGapXs = SizedBox(width: xs);

  /// Horizontal gap - small
  static const SizedBox horizontalGapSm = SizedBox(width: sm);

  /// Horizontal gap - medium
  static const SizedBox horizontalGapMd = SizedBox(width: md);

  /// Horizontal gap - large
  static const SizedBox horizontalGapLg = SizedBox(width: lg);
}
