// lib/shared/widgets/app_text_field.dart

// Layer: presentation — themed single-line text field.

import 'package:flutter/material.dart';

import 'package:scanner/core/theme/app_dimensions.dart';

/// Text field that merges caller fields with [InputDecorationTheme].
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.controller,
    super.key,
    this.hint,
    this.errorText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefix,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefix;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final decoration = InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      prefix: prefix,
      suffix: suffix,
      contentPadding: theme.inputDecorationTheme.contentPadding ??
          const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingS,
          ),
    ).applyDefaults(theme.inputDecorationTheme);

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: decoration,
    );
  }
}
