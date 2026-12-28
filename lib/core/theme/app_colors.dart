import 'package:flutter/material.dart';

/// Doctor Connect Material Design 3 semantic color tokens.
abstract final class AppColors {
  // Primary Brand Palette
  static const Color primary = Color(0xFF1769AA); // Medical Blue
  static const Color primaryDark = Color(0xFF7CC4FA);
  static const Color primaryContainer = Color(0xFFD6E9FA);
  static const Color onPrimaryContainer = Color(0xFF0A3356);

  // Secondary & Accent
  static const Color secondary = Color(0xFF63B7AE); // Soft Teal
  static const Color secondaryContainer = Color(0xFFDDF3F0);
  static const Color onSecondaryContainer = Color(0xFF124640);

  static const Color accent = Color(0xFFF3C66A); // Soft Amber
  static const Color accentContainer = Color(0xFFFFF4DC);
  static const Color onAccentContainer = Color(0xFF6B4A08);

  // Neutral Surfaces
  static const Color lightBackground = Color(0xFFF4F8FC); // Very light blue
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEAF2F9);
  static const Color lightOutline = Color(0xFFD7E3EE);

  static const Color darkBackground = Color(0xFF0D141C);
  static const Color darkSurface = Color(0xFF151F2A);
  static const Color darkSurfaceVariant = Color(0xFF1E2B3A);
  static const Color darkOutline = Color(0xFF2B3C4E);

  // Semantic Feedback Colors
  static const Color success = Color(0xFF3E9E6E); // Soft Green
  static const Color successContainer = Color(0xFFE6F6EE);
  static const Color onSuccessContainer = Color(0xFF175536);

  static const Color warning = Color(0xFFD69A28);
  static const Color warningContainer = Color(0xFFFFF4DC);
  static const Color onWarningContainer = Color(0xFF6B4A08);

  static const Color error = Color(0xFFD95353); // Soft Red
  static const Color errorContainer = Color(0xFFFDECEC);
  static const Color onErrorContainer = Color(0xFF7C1F1F);

  static const Color info = Color(0xFF1769AA);
  static const Color infoContainer = Color(0xFFE3F0FB);
}
