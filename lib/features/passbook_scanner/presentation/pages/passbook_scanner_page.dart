// lib/features/passbook_scanner/presentation/pages/passbook_scanner_page.dart
// presentation layer

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/di/injection_container.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/utils/scan_image_picker.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_bloc.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_event.dart';
import 'package:scanner/features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart';
import 'package:scanner/features/passbook_scanner/presentation/bloc/passbook_scanner_event.dart';
import 'package:scanner/features/passbook_scanner/presentation/bloc/passbook_scanner_state.dart';
import 'package:scanner/features/passbook_scanner/presentation/widgets/bank_details_widget.dart';
import 'package:scanner/shared/widgets/app_error_widget.dart';
import 'package:scanner/shared/widgets/app_image_preview.dart';
import 'package:scanner/shared/widgets/app_loader.dart';
import 'package:scanner/shared/widgets/app_primary_button.dart';
import 'package:scanner/shared/widgets/app_scaffold.dart';
import 'package:scanner/shared/widgets/app_secondary_button.dart';

/// Passbook capture (gallery primary / camera) and OCR parse flow.
class PassbookScannerPage extends StatelessWidget {
  const PassbookScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PassbookScannerBloc>(
      create: (_) => sl<PassbookScannerBloc>(),
      child: BlocListener<PassbookScannerBloc, PassbookScanState>(
        listenWhen: (previous, current) => current is PassbookScanSuccess,
        listener: (context, state) {
          if (state is PassbookScanSuccess) {
            sl<ScanHistoryBloc>().add(
              ScanHistoryPassbookRecorded(state.bankDetails),
            );
          }
        },
        child: const AppScaffold(
          title: AppStrings.passbookScannerPageTitle,
          body: _PassbookScannerBody(),
        ),
      ),
    );
  }
}

class _PassbookScannerBody extends StatelessWidget {
  const _PassbookScannerBody();

  Future<void> _pickAndDispatch(
    BuildContext context,
    ImageSource source,
  ) async {
    final XFile? file = await ScanImagePicker().pick(source);
    if (!context.mounted) {
      return;
    }
    if (file == null) {
      return;
    }
    context.read<PassbookScannerBloc>().add(
          PassbookImageCaptured(imagePath: file.path),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PassbookScannerBloc, PassbookScanState>(
      builder: (context, state) {
        return switch (state) {
          PassbookScanInitial() => Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: AppPrimaryButton(
                      label: AppStrings.passbookScannerPickFromGallery,
                      onPressed: () => _pickAndDispatch(
                        context,
                        ImageSource.gallery,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  SizedBox(
                    width: double.infinity,
                    child: AppSecondaryButton(
                      label: AppStrings.passbookScannerScanWithCamera,
                      onPressed: () => _pickAndDispatch(
                        context,
                        ImageSource.camera,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          PassbookScanLoading() => const AppLoader(
              message: AppStrings.passbookScannerExtractingBankDetails,
            ),
          PassbookScanSuccess(
            :final bankDetails,
            :final imagePath,
          ) =>
            SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppImagePreview(imagePath: imagePath),
                  const SizedBox(height: AppDimensions.paddingM),
                  BankDetailsWidget(bankDetails: bankDetails),
                  const SizedBox(height: AppDimensions.paddingL),
                  SizedBox(
                    width: double.infinity,
                    child: AppSecondaryButton(
                      label: AppStrings.passbookScannerScanAgain,
                      onPressed: () {
                        context.read<PassbookScannerBloc>().add(
                              const PassbookScanReset(),
                            );
                      },
                    ),
                  ),
                ],
              ),
            ),
          PassbookScanFailure(:final message) => AppErrorWidget(
              message: message,
              onRetry: () {
                context.read<PassbookScannerBloc>().add(
                      const PassbookScanReset(),
                    );
              },
            ),
        };
      },
    );
  }
}
