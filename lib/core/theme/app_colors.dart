// lib/core/theme/app_colors.dart

// Layer: core — semantic color tokens for light and dark themes.

import 'package:flutter/material.dart';

/// Central palette and role colors. Light-theme values are unprefixed;
/// dark-theme counterparts use the `dark` prefix (e.g. [darkPrimary]).
abstract final class AppColors {
  // --- Brand & key surfaces (light) ---
  static const Color primary = Color(0xFF1565C0);
  static const Color secondary = Color(0xFF00897B);
  static const Color accent = Color(0xFFFFA000);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2E7D32);

  // --- Brand & key surfaces (dark) ---
  static const Color darkPrimary = Color(0xFF90CAF9);
  static const Color darkSecondary = Color(0xFF4DB6AC);
  static const Color darkAccent = Color(0xFFFFD54F);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkError = Color(0xFFF2B8B5);
  static const Color darkSuccess = Color(0xFF81C784);

  // --- Text roles (light): primary / secondary / hint + on-surface roles ---
  static const Color textPrimary = Color(0xFF1C1B1F);
  static const Color textSecondary = Color(0xFF49454F);
  static const Color textHint = Color(0xFF79747E);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1C1B1F);

  // --- Text roles (dark) ---
  static const Color darkTextPrimary = Color(0xFFE6E1E5);
  static const Color darkTextSecondary = Color(0xFFCAC4D0);
  static const Color darkTextHint = Color(0xFF938F99);
  static const Color darkOnPrimary = Color(0xFF003258);
  static const Color darkOnSecondary = Color(0xFF002822);
  static const Color darkOnSurface = Color(0xFFE6E1E5);

  // --- Card / passbook (light) ---
  static const Color cardBackground = Color(0xFFE3F2FD);
  static const Color maskedDigit = Color(0xFF9E9E9E);

  /// Fully transparent (e.g. disable Material 3 surface tint overlays).
  static const Color transparent = Color(0x00000000);

  // --- Card / passbook (dark) ---
  static const Color darkCardBackground = Color(0xFF263238);
  static const Color darkMaskedDigit = Color(0xFF78909C);
}
