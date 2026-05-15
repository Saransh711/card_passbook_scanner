// lib/shared/widgets/app_scaffold.dart

// Layer: presentation — app-wide scaffold + app bar chrome.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';

/// [Scaffold] with a consistent [AppBar] built from theme tokens.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.title,
    required this.body,
    super.key,
    this.actions,
    this.fab,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: AppTextStyles.appBarTitle(
            brightness: brightness,
            foreground: colorScheme.onSurface,
          ),
        ),
        actions: actions,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: AppDimensions.elevationNone,
        scrolledUnderElevation: AppDimensions.elevationNone,
        surfaceTintColor: AppColors.transparent,
        titleSpacing: AppDimensions.paddingM,
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingS,
        ),
      ),
      floatingActionButton: fab,
      body: body,
    );
  }
}
