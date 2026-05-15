// lib/shared/widgets/app_loader.dart

// Layer: presentation — full-width loading indicator with optional caption.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';

/// Centered progress indicator; [message] appears below when non-null.
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: AppDimensions.strokeWidthS,
          ),
          if (message case final String msg) ...[
            const SizedBox(height: AppDimensions.paddingM),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(brightness: brightness),
            ),
          ],
        ],
      ),
    );
  }
}
