// lib/core/constants/app_strings.dart

/// Centralised user-visible copy for scanner flows.
///
/// Use these constants from presentation layer widgets and BLoC error
/// emissions instead of inline string literals.
abstract final class AppStrings {
  AppStrings._();

  // ---------------------------------------------------------------------------
  // Common
  // ---------------------------------------------------------------------------

  static const String retry = 'Retry';
  static const String loading = 'Loading…';
  static const String noData = 'No data available';
  static const String permissionDenied = 'Permission denied';
  static const String invalidScan = 'Invalid scan';

  static const String genericErrorTitle = 'Something went wrong';
  static const String genericErrorBody =
      'Please try again. If the problem continues, check your connection and permissions.';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String openSettings = 'Open settings';

  /// Root window and task-switcher title for the scanner app.
  static const String appTitle = 'Card & Passbook Scanner';

  // ---------------------------------------------------------------------------
  // Home
  // ---------------------------------------------------------------------------

  static const String homePageTitle = 'Scanner App';
  static const String homeCardCreditDebitTitle = 'Credit / Debit Card';
  static const String homeCardPassbookTitle = 'Bank Passbook';
  static const String homeRecentScansTitle = 'Recent Scans';
  static const String homeRecentScansEmpty =
      'No scans yet. Capture a card or passbook to see them here.';
  static const String homeRecentScansKindCard = 'Card';
  static const String homeRecentScansKindPassbook = 'Passbook';

  // ---------------------------------------------------------------------------
  // Card scanner — screen chrome
  // ---------------------------------------------------------------------------

  static const String cardScannerScreenTitle = 'Scan card';
  static const String cardScannerAppBarTitle = 'Card scanner';
  /// App bar title for the card scanner screen.
  static const String cardScannerPageTitle = 'Card Scanner';
  static const String cardScannerInstructionsTitle = 'How to scan';
  static const String cardScannerInstructionsBody =
      'Place the card flat in the frame. Ensure the number and expiry are visible and not blurred.';
  static const String cardScannerPreviewLabel = 'Preview';

  // ---------------------------------------------------------------------------
  // Card scanner — actions
  // ---------------------------------------------------------------------------

  static const String cardScannerCapturePhoto = 'Capture photo';
  static const String cardScannerChooseFromGallery = 'Choose from gallery';
  static const String cardScannerScanWithCamera = 'Scan with Camera';
  static const String cardScannerPickFromGallery = 'Pick from Gallery';
  static const String cardScannerExtractingCardData = 'Extracting card data...';
  static const String cardScannerRetake = 'Retake';
  static const String cardScannerUsePhoto = 'Use photo';
  static const String cardScannerScanAgain = 'Scan Again';
  static const String cardScannerContinue = 'Continue';
  static const String cardScannerDone = 'Done';

  // ---------------------------------------------------------------------------
  // Card scanner — field labels
  // ---------------------------------------------------------------------------

  static const String cardScannerLabelCardNumber = 'Card number';
  static const String cardScannerLabelExpiryDate = 'Expiry date';
  static const String cardScannerLabelCardholderName = 'Cardholder name';
  static const String cardScannerLabelCardNetwork = 'Network';
  static const String cardScannerCardTypeUnknown = 'Unknown';
  static const String cardScannerCardTypeVisa = 'Visa';
  static const String cardScannerCardTypeMastercard = 'Mastercard';
  static const String cardScannerCardTypeAmex = 'American Express';
  static const String cardScannerCardTypeRupay = 'RuPay';
  static const String cardScannerSectionDetailsTitle = 'Card details';

  // ---------------------------------------------------------------------------
  // Card scanner — hints / empty states
  // ---------------------------------------------------------------------------

  static const String cardScannerHintNoImageYet = 'No image captured yet';
  static const String cardScannerHintAlignCard = 'Align the card within the guides';

  // ---------------------------------------------------------------------------
  // Card scanner — errors
  // ---------------------------------------------------------------------------

  static const String cardScannerErrorCameraInit =
      'Could not start the camera. Check that no other app is using it.';
  static const String cardScannerErrorCameraCapture =
      'Could not capture a photo. Try again or pick an image from the gallery.';
  static const String cardScannerErrorGalleryPick =
      'Could not open the gallery or read the selected image.';
  static const String cardScannerErrorOcr =
      'Could not read text from the image. Try better lighting and a steady shot.';
  static const String imageTooBlurry =
      'The image looks too blurry or has no readable text. Hold steady, add light, and try again.';
  static const String cardScannerErrorParse =
      'Could not recognise card details from the text. Retake with the full front of the card visible.';
  static const String cardScannerInvalidTryAgain =
      'Invalid scan. Please try again with a clear photo of the front of your card.';
  static const String cardScannerErrorInvalidCardNumber =
      'The card number does not look valid. Check for misread digits and try again.';
  static const String cardScannerErrorCardExpired =
      'This card appears to be expired. Use a card with a future expiry date.';
  static const String cardScannerErrorMissingExpiry =
      'Expiry date could not be found. Ensure the expiry is visible in the photo.';
  static const String cardScannerErrorMissingCardNumber =
      'Card number could not be found. Ensure the full number is visible.';
  static const String cardScannerErrorPermissionCamera =
      'Camera access is required to scan your card. Allow camera permission in settings.';
  static const String cardScannerErrorPermissionPhotos =
      'Photo library access is required to pick an image. Allow photos permission in settings.';
  static const String cardScannerErrorUnexpected =
      'An unexpected error occurred while scanning your card.';
  static const String duplicateScanDetected =
      'This card was already scanned. Capture a different card or reset to scan again.';

  // ---------------------------------------------------------------------------
  // Passbook scanner — screen chrome
  // ---------------------------------------------------------------------------

  static const String passbookScannerScreenTitle = 'Scan passbook';
  static const String passbookScannerAppBarTitle = 'Passbook scanner';
  /// App bar title for the passbook scanner screen.
  static const String passbookScannerPageTitle = 'Passbook Scanner';
  static const String passbookScannerInstructionsTitle = 'How to scan';
  static const String passbookScannerInstructionsBody =
      'Open the passbook to the page with printed account details. Keep text straight and in focus.';
  static const String passbookScannerPreviewLabel = 'Preview';

  // ---------------------------------------------------------------------------
  // Passbook scanner — actions
  // ---------------------------------------------------------------------------

  static const String passbookScannerCapturePhoto = 'Capture photo';
  static const String passbookScannerChooseFromGallery = 'Choose from gallery';
  static const String passbookScannerScanWithCamera = 'Scan with Camera';
  static const String passbookScannerPickFromGallery = 'Pick from Gallery';
  static const String passbookScannerExtractingBankDetails =
      'Extracting bank details...';
  static const String passbookScannerRetake = 'Retake';
  static const String passbookScannerUsePhoto = 'Use photo';
  static const String passbookScannerScanAgain = 'Scan again';
  static const String passbookScannerContinue = 'Continue';
  static const String passbookScannerDone = 'Done';

  // ---------------------------------------------------------------------------
  // Passbook scanner — field labels
  // ---------------------------------------------------------------------------

  static const String passbookScannerSectionDetailsTitle = 'Bank details';
  static const String passbookScannerLabelAccountNumber = 'Account number';
  static const String passbookScannerLabelIfsc = 'IFSC code';
  static const String passbookScannerLabelBankName = 'Bank name';
  static const String passbookScannerLabelBranchName = 'Branch';
  static const String passbookScannerLabelAccountHolderName = 'Account holder name';
  static const String passbookScannerLabelAccountType = 'Account type';
  static const String passbookScannerLabelMicr = 'MICR code';

  // ---------------------------------------------------------------------------
  // Passbook scanner — hints / empty states
  // ---------------------------------------------------------------------------

  static const String passbookScannerHintNoImageYet = 'No image captured yet';
  static const String passbookScannerHintAlignPassbook =
      'Align the printed details within the frame';

  // ---------------------------------------------------------------------------
  // Passbook scanner — errors
  // ---------------------------------------------------------------------------

  static const String passbookScannerErrorCameraInit =
      'Could not start the camera. Check that no other app is using it.';
  static const String passbookScannerErrorCameraCapture =
      'Could not capture a photo. Try again or pick an image from the gallery.';
  static const String passbookScannerErrorGalleryPick =
      'Could not open the gallery or read the selected image.';
  static const String passbookScannerErrorOcr =
      'Could not read text from the image. Try better lighting and a steady shot.';
  static const String passbookScannerErrorParse =
      'Could not recognise bank details from the text. Retake with the account block clearly visible.';
  static const String passbookScannerInvalidTryAgain =
      'Invalid scan. Please try again with a clear photo of your passbook account page.';
  static const String passbookScannerErrorInvalidIfsc =
      'The IFSC code does not look valid. Check for misread characters and try again.';
  static const String passbookScannerErrorInvalidAccountNumber =
      'The account number could not be validated. Verify digits and try again.';
  static const String passbookScannerErrorMissingAccountNumber =
      'Account number could not be found. Ensure it is visible on the scanned page.';
  static const String passbookScannerErrorMissingIfsc =
      'IFSC code could not be found. Ensure it is printed and visible in the photo.';
  static const String passbookScannerErrorPermissionCamera =
      'Camera access is required to scan your passbook. Allow camera permission in settings.';
  static const String passbookScannerErrorPermissionPhotos =
      'Photo library access is required to pick an image. Allow photos permission in settings.';
  static const String passbookScannerErrorUnexpected =
      'An unexpected error occurred while scanning your passbook.';
}
