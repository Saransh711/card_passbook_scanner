// lib/features/card_scanner/presentation/widgets/card_details_widget.dart
// presentation layer

import 'package:flutter/material.dart';

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';
import 'package:scanner/features/card_scanner/domain/entities/card_details.dart';

/// Read-only summary of parsed [CardDetails] inside a themed [Card].
class CardDetailsWidget extends StatelessWidget {
  const CardDetailsWidget({
    required this.cardDetails,
    super.key,
  });

  final CardDetails cardDetails;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final cardColor = brightness == Brightness.dark
        ? AppColors.darkCardBackground
        : AppColors.cardBackground;

    return Card(
      color: cardColor,
      elevation: AppDimensions.elevationNone,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: AppDimensions.opacityOutlineBorderSubtle,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.cardScannerSectionDetailsTitle,
              style: AppTextStyles.bodyLarge(brightness: brightness).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            _MaskedCardNumberRow(maskedNumber: cardDetails.maskedNumber),
            const SizedBox(height: AppDimensions.paddingM),
            _CardTypeBadge(cardType: cardDetails.cardType),
            const SizedBox(height: AppDimensions.paddingM),
            _DetailRow(
              label: AppStrings.cardScannerLabelExpiryDate,
              value: cardDetails.expiryDate,
              brightness: brightness,
            ),
            const SizedBox(height: AppDimensions.paddingS),
            _DetailRow(
              label: AppStrings.cardScannerLabelCardholderName,
              value: cardDetails.cardHolderName,
              brightness: brightness,
            ),
          ],
        ),
      ),
    );
  }
}

class _MaskedCardNumberRow extends StatelessWidget {
  const _MaskedCardNumberRow({required this.maskedNumber});

  final String maskedNumber;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final visibleDigitColor = colorScheme.primary;
    final maskedColor = brightness == Brightness.dark
        ? AppColors.darkMaskedDigit
        : AppColors.maskedDigit;
    final separatorColor = brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    final baseStyle = AppTextStyles.cardNumber(brightness: brightness);

    final spans = <InlineSpan>[];
    for (var i = 0; i < maskedNumber.length; i++) {
      final ch = maskedNumber[i];
      final isDigit = ch.compareTo('0') >= 0 && ch.compareTo('9') <= 0;
      final isMaskedSymbol =
          ch == 'X' || ch == 'x' || ch == '*' || ch == '•' || ch == '#';
      final Color charColor = isDigit
          ? visibleDigitColor
          : isMaskedSymbol
              ? maskedColor
              : separatorColor;
      spans.add(
        TextSpan(
          text: ch,
          style: baseStyle.copyWith(color: charColor),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.cardScannerLabelCardNumber,
          style: AppTextStyles.labelMedium(brightness: brightness),
        ),
        const SizedBox(height: AppDimensions.paddingXS),
        RichText(
          text: TextSpan(children: spans),
        ),
      ],
    );
  }
}

class _CardTypeBadge extends StatelessWidget {
  const _CardTypeBadge({required this.cardType});

  final CardType cardType;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final label = _cardTypeLabel(cardType);

    return Chip(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingS),
      label: Text(
        label,
        style: AppTextStyles.labelMedium(brightness: brightness).copyWith(
          color: colorScheme.primary,
        ),
      ),
      side: BorderSide(
        color: colorScheme.primary.withValues(
          alpha: AppDimensions.opacityChipOutline,
        ),
      ),
      backgroundColor: colorScheme.primary.withValues(
        alpha: AppDimensions.opacityChipBackground,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.brightness,
  });

  final String label;
  final String? value;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final trimmed = value?.trim() ?? '';
    final display = trimmed.isNotEmpty ? trimmed : AppStrings.noData;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTextStyles.labelMedium(brightness: brightness),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            display,
            style: AppTextStyles.bodyMedium(brightness: brightness),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

String _cardTypeLabel(CardType type) {
  return switch (type) {
    CardType.visa => AppStrings.cardScannerCardTypeVisa,
    CardType.mastercard => AppStrings.cardScannerCardTypeMastercard,
    CardType.amex => AppStrings.cardScannerCardTypeAmex,
    CardType.rupay => AppStrings.cardScannerCardTypeRupay,
    CardType.unknown => AppStrings.cardScannerCardTypeUnknown,
  };
}
