// lib/core/theme/app_theme.dart

// Layer: core — [ThemeData] for light and dark modes.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';

/// Application [ThemeData] built from [AppColors], [AppTextStyles], and
/// [AppDimensions].
abstract final class AppTheme {
  static ThemeData light() {
    const brightness = Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onPrimary,
      tertiary: AppColors.accent,
      error: AppColors.error,
      onError: AppColors.onPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge:
            AppTextStyles.headlineLarge(brightness: brightness),
        headlineMedium:
            AppTextStyles.headlineMedium(brightness: brightness),
        headlineSmall:
            AppTextStyles.headlineSmall(brightness: brightness),
        bodyLarge: AppTextStyles.bodyLarge(brightness: brightness),
        bodyMedium: AppTextStyles.bodyMedium(brightness: brightness),
        bodySmall: AppTextStyles.bodySmall(brightness: brightness),
        labelLarge: AppTextStyles.labelLarge(brightness: brightness),
        labelMedium: AppTextStyles.labelMedium(brightness: brightness),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingS,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: AppDimensions.strokeWidthS,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppDimensions.strokeWidthS,
          ),
        ),
        labelStyle: AppTextStyles.bodyMedium(brightness: brightness).copyWith(
          color: AppColors.textSecondary,
        ),
        hintStyle: AppTextStyles.bodyMedium(brightness: brightness).copyWith(
          color: AppColors.textHint,
        ),
        floatingLabelStyle:
            AppTextStyles.labelLarge(brightness: brightness).copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: AppDimensions.elevationNone,
          minimumSize: const Size(AppDimensions.buttonMinWidth, AppDimensions.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingL,
            vertical: AppDimensions.paddingS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: AppTextStyles.labelLarge(brightness: brightness).copyWith(
            color: colorScheme.onPrimary,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppDimensions.buttonMinWidth, AppDimensions.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          foregroundColor: colorScheme.primary,
          textStyle: AppTextStyles.labelLarge(brightness: brightness),
        ),
      ),
    );
  }

  static ThemeData dark() {
    const brightness = Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.darkPrimary,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkOnSecondary,
      tertiary: AppColors.darkAccent,
      error: AppColors.darkError,
      onError: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge:
            AppTextStyles.headlineLarge(brightness: brightness),
        headlineMedium:
            AppTextStyles.headlineMedium(brightness: brightness),
        headlineSmall:
            AppTextStyles.headlineSmall(brightness: brightness),
        bodyLarge: AppTextStyles.bodyLarge(brightness: brightness),
        bodyMedium: AppTextStyles.bodyMedium(brightness: brightness),
        bodySmall: AppTextStyles.bodySmall(brightness: brightness),
        labelLarge: AppTextStyles.labelLarge(brightness: brightness),
        labelMedium: AppTextStyles.labelMedium(brightness: brightness),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingS,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: AppDimensions.strokeWidthS,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          borderSide: BorderSide(
            color: colorScheme.error,
            width: AppDimensions.strokeWidthS,
          ),
        ),
        labelStyle: AppTextStyles.bodyMedium(brightness: brightness).copyWith(
          color: AppColors.darkTextSecondary,
        ),
        hintStyle: AppTextStyles.bodyMedium(brightness: brightness).copyWith(
          color: AppColors.darkTextHint,
        ),
        floatingLabelStyle:
            AppTextStyles.labelLarge(brightness: brightness).copyWith(
          color: AppColors.darkTextSecondary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: AppDimensions.elevationNone,
          minimumSize: const Size(AppDimensions.buttonMinWidth, AppDimensions.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingL,
            vertical: AppDimensions.paddingS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: AppTextStyles.labelLarge(brightness: brightness).copyWith(
            color: colorScheme.onPrimary,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppDimensions.buttonMinWidth, AppDimensions.buttonHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          foregroundColor: colorScheme.primary,
          textStyle: AppTextStyles.labelLarge(brightness: brightness),
        ),
      ),
    );
  }
}
