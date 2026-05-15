import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import 'package:scanner/core/constants/app_strings.dart';
import 'package:scanner/core/di/injection_container.dart';
import 'package:scanner/core/theme/app_dimensions.dart';
import 'package:scanner/core/utils/scan_image_picker.dart';
import 'package:scanner/features/card_scanner/presentation/bloc/card_scanner_bloc.dart';
import 'package:scanner/features/card_scanner/presentation/bloc/card_scanner_event.dart';
import 'package:scanner/features/card_scanner/presentation/bloc/card_scanner_state.dart';
import 'package:scanner/features/card_scanner/presentation/widgets/card_details_widget.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_bloc.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_event.dart';
import 'package:scanner/shared/widgets/app_error_widget.dart';
import 'package:scanner/shared/widgets/app_image_preview.dart';
import 'package:scanner/shared/widgets/app_loader.dart';
import 'package:scanner/shared/widgets/app_primary_button.dart';
import 'package:scanner/shared/widgets/app_scaffold.dart';
import 'package:scanner/shared/widgets/app_secondary_button.dart';

class CardScannerPage extends StatelessWidget {
  const CardScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CardScannerBloc>(
      create: (_) => sl<CardScannerBloc>(),
      child: BlocListener<CardScannerBloc, CardScanState>(
        listenWhen: (previous, current) => current is CardScanSuccess,
        listener: (context, state) {
          if (state is CardScanSuccess) {
            sl<ScanHistoryBloc>().add(
              ScanHistoryCardRecorded(state.cardDetails),
            );
          }
        },
        child: const AppScaffold(
          title: AppStrings.cardScannerPageTitle,
          body: _CardScannerBody(),
        ),
      ),
    );
  }
}

class _CardScannerBody extends StatelessWidget {
  const _CardScannerBody();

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
    context.read<CardScannerBloc>().add(
          CardImageCaptured(imagePath: file.path),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CardScannerBloc, CardScanState>(
      builder: (context, state) {
        return switch (state) {
          CardScanInitial() => Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: AppPrimaryButton(
                      label: AppStrings.cardScannerScanWithCamera,
                      onPressed: () => _pickAndDispatch(
                        context,
                        ImageSource.camera,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingM),
                  SizedBox(
                    width: double.infinity,
                    child: AppSecondaryButton(
                      label: AppStrings.cardScannerPickFromGallery,
                      onPressed: () => _pickAndDispatch(
                        context,
                        ImageSource.gallery,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          CardScanLoading() => const AppLoader(
              message: AppStrings.cardScannerExtractingCardData,
            ),
          CardScanSuccess(
            :final cardDetails,
            :final imagePath,
          ) =>
            SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppImagePreview(imagePath: imagePath),
                  const SizedBox(height: AppDimensions.paddingM),
                  CardDetailsWidget(cardDetails: cardDetails),
                  const SizedBox(height: AppDimensions.paddingL),
                  SizedBox(
                    width: double.infinity,
                    child: AppSecondaryButton(
                      label: AppStrings.cardScannerScanAgain,
                      onPressed: () {
                        context.read<CardScannerBloc>().add(
                              const CardScanReset(),
                            );
                      },
                    ),
                  ),
                ],
              ),
            ),
          CardScanFailure(:final message) => AppErrorWidget(
              message: message,
              onRetry: () {
                context.read<CardScannerBloc>().add(const CardScanReset());
              },
            ),
        };
      },
    );
  }
}
