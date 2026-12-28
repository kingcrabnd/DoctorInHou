import 'package:flutter/material.dart';

/// Roboto-based Material Design 3 typography hierarchy with comfortable
/// readability for clinicians across all age groups.
abstract final class AppTypography {
  static const String fontFamily = 'Roboto';

  static TextTheme buildTextTheme(TextTheme base) {
    final themed = base.apply(fontFamily: fontFamily);
    return themed.copyWith(
      displaySmall: themed.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.2,
      ),
      headlineLarge: themed.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
      ),
      headlineMedium: themed.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.28,
      ),
      headlineSmall: themed.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        height: 1.3,
      ),
      titleLarge: themed.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        height: 1.32,
      ),
      titleMedium: themed.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleSmall: themed.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: themed.bodyLarge?.copyWith(
        height: 1.5,
      ),
      bodyMedium: themed.bodyMedium?.copyWith(
        height: 1.48,
      ),
      bodySmall: themed.bodySmall?.copyWith(
        height: 1.4,
      ),
      labelLarge: themed.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: themed.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
      ),
    );
  }
}
