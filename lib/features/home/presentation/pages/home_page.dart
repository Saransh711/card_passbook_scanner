// lib/features/home/presentation/pages/home_page.dart
// presentation layer

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/theme/app_colors.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/theme/app_text_styles.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_bloc.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_state.dart';
import 'package:scanner/features/home/presentation/models/scan_history_entry.dart';
import 'package:scanner/features/passbook_scanner/domain/entities/bank_details.dart';
import 'package:scanner/shared/widgets/app_scaffold.dart';

/// Landing screen: choose card scan or passbook scan.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: AppStrings.homePageTitle,
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _RecentScansSection(),
            const SizedBox(height: AppDimensions.paddingM),
            Expanded(
              child: _ScanOptionCard(
                title: AppStrings.homeCardCreditDebitTitle,
                icon: Icons.credit_card_rounded,
                onTap: () {
                  Navigator.of(context).pushNamed('/card');
                },
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            Expanded(
              child: _ScanOptionCard(
                title: AppStrings.homeCardPassbookTitle,
                icon: Icons.menu_book_rounded,
                onTap: () {
                  Navigator.of(context).pushNamed('/passbook');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentScansSection extends StatelessWidget {
  const _RecentScansSection();

  static const double _maxSectionHeight = 220;

  String _passbookSubtitle(BankDetails d) {
    final ifsc = d.ifscCode?.trim();
    final acct = d.accountNumber?.replaceAll(RegExp(r'\s'), '').trim();
    final bank = d.bankName?.trim();
    final parts = <String>[
      if (ifsc != null && ifsc.isNotEmpty) ifsc,
      if (acct != null && acct.isNotEmpty) acct,
      if (bank != null && bank.isNotEmpty) bank,
    ];
    if (parts.isEmpty) {
      return AppStrings.noData;
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final fill = brightness == Brightness.dark
        ? AppColors.darkCardBackground
        : AppColors.cardBackground;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.homeRecentScansTitle,
          style: AppTextStyles.headlineSmall(brightness: brightness).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: _maxSectionHeight),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(AppDimensions.radiusL),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(
                  alpha: AppDimensions.opacityOutlineBorderSubtle,
                ),
              ),
            ),
            child: BlocBuilder<ScanHistoryBloc, ScanHistoryState>(
              builder: (context, state) {
                if (state.entries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.paddingM),
                      child: Text(
                        AppStrings.homeRecentScansEmpty,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall(
                          brightness: brightness,
                        ).copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.paddingS,
                  ),
                  itemCount: state.entries.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: colorScheme.outlineVariant.withValues(
                      alpha: AppDimensions.opacityOutlineBorderSubtle,
                    ),
                  ),
                  itemBuilder: (context, index) {
                    final entry = state.entries[index];
                    return switch (entry) {
                      ScanHistoryCardEntry(:final details) => ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.credit_card_rounded,
                            color: colorScheme.primary,
                          ),
                          title: Text(
                            AppStrings.homeRecentScansKindCard,
                            style: AppTextStyles.labelLarge(
                              brightness: brightness,
                            ),
                          ),
                          subtitle: Text(
                            details.maskedNumber,
                            style: AppTextStyles.bodySmall(
                              brightness: brightness,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ScanHistoryPassbookEntry(:final details) => ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.menu_book_rounded,
                            color: colorScheme.primary,
                          ),
                          title: Text(
                            AppStrings.homeRecentScansKindPassbook,
                            style: AppTextStyles.labelLarge(
                              brightness: brightness,
                            ),
                          ),
                          subtitle: Text(
                            _passbookSubtitle(details),
                            style: AppTextStyles.bodySmall(
                              brightness: brightness,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    };
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanOptionCard extends StatelessWidget {
  const _ScanOptionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final fill = brightness == Brightness.dark
        ? AppColors.darkCardBackground
        : AppColors.cardBackground;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        child: Ink(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(
                alpha: AppDimensions.opacityOutlineBorderSubtle,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingL,
              vertical: AppDimensions.paddingM,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: AppDimensions.homeScanOptionIconSize,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: AppDimensions.paddingL),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.bodyLarge(brightness: brightness).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
