// lib/features/passbook_scanner/presentation/widgets/bank_details_widget.dart
// presentation layer

import 'package:flutter/material.dart';

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';

/// Read-only summary of parsed [BankDetails] inside a themed [Card].
class BankDetailsWidget extends StatelessWidget {
  const BankDetailsWidget({
    required this.bankDetails,
    super.key,
  });

  final BankDetails bankDetails;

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
              AppStrings.passbookScannerSectionDetailsTitle,
              style: AppTextStyles.bodyLarge(brightness: brightness).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            _DetailRow(
              label: AppStrings.passbookScannerLabelAccountHolderName,
              value: bankDetails.accountHolderName,
              brightness: brightness,
            ),
            const SizedBox(height: AppDimensions.paddingS),
            _AccountNumberBlock(
              accountNumber: bankDetails.accountNumber,
              brightness: brightness,
            ),
            const SizedBox(height: AppDimensions.paddingS),
            _DetailRow(
              label: AppStrings.passbookScannerLabelIfsc,
              value: bankDetails.ifscCode,
              brightness: brightness,
              valueMonospace: true,
            ),
            const SizedBox(height: AppDimensions.paddingS),
            _DetailRow(
              label: AppStrings.passbookScannerLabelBankName,
              value: bankDetails.bankName,
              brightness: brightness,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountNumberBlock extends StatelessWidget {
  const _AccountNumberBlock({
    required this.accountNumber,
    required this.brightness,
  });

  final String? accountNumber;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final trimmed = accountNumber?.trim() ?? '';
    final display = trimmed.isNotEmpty ? trimmed : AppStrings.noData;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.passbookScannerLabelAccountNumber,
          style: AppTextStyles.labelMedium(brightness: brightness),
        ),
        const SizedBox(height: AppDimensions.paddingXS),
        Text(
          display,
          style: AppTextStyles.cardNumber(brightness: brightness),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.brightness,
    this.valueMonospace = false,
  });

  final String label;
  final String? value;
  final Brightness brightness;
  final bool valueMonospace;

  @override
  Widget build(BuildContext context) {
    final trimmed = value?.trim() ?? '';
    final display = trimmed.isNotEmpty ? trimmed : AppStrings.noData;

    final valueStyle = valueMonospace
        ? AppTextStyles.cardNumber(brightness: brightness)
        : AppTextStyles.bodyMedium(brightness: brightness);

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
            style: valueStyle,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
