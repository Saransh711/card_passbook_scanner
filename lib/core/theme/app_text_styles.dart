// lib/core/theme/app_text_styles.dart

// Layer: core — reusable TextStyles; colors come from AppColors by brightness.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';

/// Typography helpers aligned with Material 3 scale. Pass brightness so
/// colors match the active theme.
abstract final class AppTextStyles {
  static Color _textPrimary(Brightness brightness) =>
      brightness == Brightness.dark
          ? AppColors.darkTextPrimary
          : AppColors.textPrimary;

  static Color _textSecondary(Brightness brightness) =>
      brightness == Brightness.dark
          ? AppColors.darkTextSecondary
          : AppColors.textSecondary;

  static TextStyle headlineLarge({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeHeadlineLarge,
        fontWeight: FontWeight.w400,
        height: AppDimensions.lineHeightHeadlineLarge,
        letterSpacing: AppDimensions.letterSpacingHeadlineLarge,
        color: _textPrimary(brightness),
      );

  static TextStyle headlineMedium({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeHeadlineMedium,
        fontWeight: FontWeight.w400,
        height: AppDimensions.lineHeightHeadlineMedium,
        letterSpacing: AppDimensions.letterSpacingHeadlineMedium,
        color: _textPrimary(brightness),
      );

  static TextStyle headlineSmall({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeHeadlineSmall,
        fontWeight: FontWeight.w400,
        height: AppDimensions.lineHeightHeadlineSmall,
        letterSpacing: AppDimensions.letterSpacingHeadlineSmall,
        color: _textPrimary(brightness),
      );

  static TextStyle bodyLarge({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeBodyLarge,
        fontWeight: FontWeight.w400,
        height: AppDimensions.lineHeightBodyLarge,
        letterSpacing: AppDimensions.letterSpacingBodyLarge,
        color: _textPrimary(brightness),
      );

  /// [AppBar] title: [bodyLarge] metrics with stronger weight; [foreground]
  /// should be the active [ColorScheme.onSurface] for correct contrast on
  /// the app bar surface.
  static TextStyle appBarTitle({
    required Color foreground,
    Brightness brightness = Brightness.light,
  }) =>
      bodyLarge(brightness: brightness).copyWith(
        fontWeight: FontWeight.w600,
        color: foreground,
      );

  static TextStyle bodyMedium({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeBodyMedium,
        fontWeight: FontWeight.w400,
        height: AppDimensions.lineHeightBodyMedium,
        letterSpacing: AppDimensions.letterSpacingBodyMedium,
        color: _textPrimary(brightness),
      );

  static TextStyle bodySmall({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeBodySmall,
        fontWeight: FontWeight.w400,
        height: AppDimensions.lineHeightBodySmall,
        letterSpacing: AppDimensions.letterSpacingBodySmall,
        color: _textSecondary(brightness),
      );

  static TextStyle labelLarge({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeLabelLarge,
        fontWeight: FontWeight.w500,
        height: AppDimensions.lineHeightLabelLarge,
        letterSpacing: AppDimensions.letterSpacingLabelLarge,
        color: _textSecondary(brightness),
      );

  static TextStyle labelMedium({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontSize: AppDimensions.fontSizeLabelMedium,
        fontWeight: FontWeight.w500,
        height: AppDimensions.lineHeightLabelMedium,
        letterSpacing: AppDimensions.letterSpacingLabelMedium,
        color: _textSecondary(brightness),
      );

  /// Monospaced, letter-spaced style for PAN / card number display.
  static TextStyle cardNumber({Brightness brightness = Brightness.light}) =>
      TextStyle(
        fontFamily: 'monospace',
        fontSize: AppDimensions.fontSizeCardNumber,
        fontWeight: FontWeight.w500,
        height: AppDimensions.lineHeightCardNumber,
        letterSpacing: AppDimensions.letterSpacingCardNumber,
        color: _textPrimary(brightness),
      );
}
