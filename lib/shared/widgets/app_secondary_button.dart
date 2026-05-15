// lib/shared/widgets/app_secondary_button.dart

// Layer: presentation — shared secondary action button.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';

/// Outlined secondary action aligned with primary button sizing.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    required this.label,
    super.key,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(
          AppDimensions.buttonMinWidth,
          AppDimensions.buttonHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingL,
          vertical: AppDimensions.paddingS,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        ),
        side: BorderSide(color: colorScheme.primary),
        foregroundColor: colorScheme.primary,
        textStyle: AppTextStyles.labelLarge(brightness: brightness),
      ),
      child: Text(label),
    );
  }
}
