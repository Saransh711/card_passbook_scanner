// lib/shared/widgets/app_primary_button.dart

// Layer: presentation — shared primary action button.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';

/// Filled primary action using the app [ElevatedButton] theme.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    required this.label,
    super.key,
    this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final themeStyle = Theme.of(context).elevatedButtonTheme.style;
    final ButtonStyle? style = isLoading
        ? themeStyle?.copyWith(
            backgroundColor: WidgetStateProperty.all<Color>(
              colorScheme.primary,
            ),
            foregroundColor: WidgetStateProperty.all<Color>(
              colorScheme.onPrimary,
            ),
          )
        : themeStyle;

    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: isLoading
          ? SizedBox(
              height: AppDimensions.iconSizeM,
              width: AppDimensions.iconSizeM,
              child: CircularProgressIndicator(
                strokeWidth: AppDimensions.strokeWidthS,
                color: colorScheme.onPrimary,
              ),
            )
          : Text(
              label,
              style: AppTextStyles.labelLarge(brightness: brightness).copyWith(
                color: colorScheme.onPrimary,
              ),
            ),
    );
  }
}
