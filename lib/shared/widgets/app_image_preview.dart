// lib/shared/widgets/app_image_preview.dart

// Layer: presentation — local image thumbnail with fixed aspect.

import 'dart:io';

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';

/// Rounded preview for a local file path; shows a placeholder when null.
class AppImagePreview extends StatelessWidget {
  const AppImagePreview({
    super.key,
    this.imagePath,
  });

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final placeholderColor = brightness == Brightness.dark
        ? AppColors.darkTextHint
        : AppColors.textHint;
    final surfaceColor = brightness == Brightness.dark
        ? AppColors.darkSurface
        : AppColors.surface;

    return AspectRatio(
      aspectRatio: AppDimensions.imagePreviewAspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        child: switch (imagePath) {
          null => ColoredBox(
              color: surfaceColor,
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  size: AppDimensions.iconSizeL,
                  color: placeholderColor,
                ),
              ),
            ),
          final String path => Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(
                  color: surfaceColor,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: AppDimensions.iconSizeL,
                      color: placeholderColor,
                    ),
                  ),
                );
              },
            ),
        },
      ),
    );
  }
}
