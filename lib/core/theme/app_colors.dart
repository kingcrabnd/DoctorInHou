import 'package:flutter/material.dart';

/// Semantic color tokens for light and dark themes.
abstract final class AppColors {
  // Brand Palette (Medical / Healthcare calm teal + slate)
  static const Color primary = Color(0xFF0E7C7B);
  static const Color primaryDark = Color(0xFF4AD2C8);
  static const Color secondary = Color(0xFF17A2B8);
  static const Color tertiary = Color(0xFF5C6BC0);

  // Neutral Surface Colors
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0F1419);
  static const Color darkSurface = Color(0xFF1A2129);

  // Feedback Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF0288D1);
}
