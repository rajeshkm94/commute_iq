import 'package:flutter/material.dart';

/// Application color palette following WCAG AA+ compliance
/// Based on the design specifications for CommuteIQ
class AppColors {
  AppColors._();

  // ============ Primary Brand Colors ============

  /// Primary brand color - Trust, Finance, Professional
  static const Color primaryLight = Color(0xFF00509D); // Midnight Blue
  static const Color primaryDark = Color(0xFF4CC9F0); // Electric Blue

  /// Secondary color - Success and savings
  static const Color secondary = Color(0xFF06D6A0); // Success Green

  // ============ Alert Colors ============

  /// Error/Alert color - Cost overruns or errors
  static const Color error = Color(0xFFD00000); // Crimson Red
  static const Color warning = Color(0xFFFFC107); // Warning Amber
  static const Color success = Color(0xFF06D6A0); // Success Green
  static const Color info = Color(0xFF0DCAF0); // Info Cyan

  // ============ Background Colors ============

  /// Light mode backgrounds
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);

  /// Dark mode backgrounds
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF2D2D2D);

  // ============ Text Colors ============

  /// Light mode text
  static const Color textPrimaryLight = Color(0xFF212529);
  static const Color textSecondaryLight = Color(0xFF6C757D);
  static const Color textTertiaryLight = Color(0xFFADB5BD);

  /// Dark mode text
  static const Color textPrimaryDark = Color(0xFFE9ECEF);
  static const Color textSecondaryDark = Color(0xFFADB5BD);
  static const Color textTertiaryDark = Color(0xFF6C757D);

  // ============ Border Colors ============

  static const Color borderLight = Color(0xFFDEE2E6);
  static const Color borderDark = Color(0xFF495057);

  // ============ Gradient Colors ============

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00509D), Color(0xFF0077B6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF06D6A0), Color(0xFF00C896)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF1E1E1E), Color(0xFF2D2D2D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============ Transport Mode Colors ============

  static const Color carColor = Color(0xFF00509D);
  static const Color bikeColor = Color(0xFF06D6A0);
  static const Color busColor = Color(0xFFFFC107);
  static const Color metroColor = Color(0xFF9C27B0);
  static const Color walkColor = Color(0xFF4CAF50);
  static const Color trainColor = Color(0xFFFF5722);
  static const Color cabColor = Color(0xFF607D8B);
  static const Color evColor = Color(0xFF00BCD4);

  // ============ Chart Colors ============

  static const List<Color> chartColors = [
    Color(0xFF00509D),
    Color(0xFF06D6A0),
    Color(0xFFFFC107),
    Color(0xFF9C27B0),
    Color(0xFF4CAF50),
    Color(0xFFFF5722),
  ];

  // ============ Eco Meter Colors ============

  static const Color ecoLow = Color(0xFFD00000); // Red - High carbon
  static const Color ecoMedium = Color(0xFFFFC107); // Yellow - Medium
  static const Color ecoHigh = Color(0xFF06D6A0); // Green - Eco friendly
  static const Color ecoFriendly = Color(0xFF06D6A0); // Alias for eco high

  // ============ Shadow Colors ============

  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowDark = Color(0x33000000);

  // ============ Overlay Colors ============

  static const Color overlayLight = Color(0x0A000000);
  static const Color overlayDark = Color(0x1AFFFFFF);

  /// Get color based on brightness
  static Color getPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? primaryDark
        : primaryLight;
  }

  /// Get text color based on brightness
  static Color getTextPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? textPrimaryDark
        : textPrimaryLight;
  }

  /// Get background color based on brightness
  static Color getBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? backgroundDark
        : backgroundLight;
  }

  /// Get surface color based on brightness
  static Color getSurface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? surfaceDark
        : surfaceLight;
  }
}
