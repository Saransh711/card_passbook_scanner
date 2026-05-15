// lib/core/theme/app_dimensions.dart

// Layer: core — spacing, radii, and layout constants.

abstract final class AppDimensions {
  static const double paddingXS = 4;
  static const double paddingS = 8;
  static const double paddingM = 16;
  static const double paddingL = 24;
  static const double paddingXL = 32;

  static const double radiusS = 4;
  static const double radiusM = 8;
  static const double radiusL = 16;
  static const double radiusXL = 24;

  /// Flat surfaces (cards, app bars) that opt out of Material elevation shadow.
  static const double elevationNone = 0;

  static const double buttonHeight = 52;
  static const double buttonMinWidth = 64;

  static const double iconSizeS = 16;
  static const double iconSizeM = 24;
  static const double iconSizeL = 32;

  /// Large feature icon on home scan tiles (`iconSizeL` × this factor).
  static const double homeScanOptionIconScale = 2;
  static const double homeScanOptionIconSize = iconSizeL * homeScanOptionIconScale;

  /// Landscape-style preview tiles (e.g. camera / gallery thumbnails).
  static const double imagePreviewAspectRatio = 4 / 3;

  /// Shared stroke width for progress rings, focused inputs, and error borders.
  static const double strokeWidthS = 2;

  /// Subtle outline alpha for cards and tiles on surfaces.
  static const double opacityOutlineBorderSubtle = 0.35;

  /// Chip outline tint strength over the theme primary color.
  static const double opacityChipOutline = 0.45;

  /// Chip background tint strength over the theme primary color.
  static const double opacityChipBackground = 0.12;

  // --- Typography (used by AppTextStyles; keep sizes out of widgets) ---

  static const double fontSizeHeadlineLarge = 32;
  static const double lineHeightHeadlineLarge = 1.25;
  static const double letterSpacingHeadlineLarge = 0;

  static const double fontSizeHeadlineMedium = 28;
  static const double lineHeightHeadlineMedium = 1.29;
  static const double letterSpacingHeadlineMedium = 0;

  static const double fontSizeHeadlineSmall = 24;
  static const double lineHeightHeadlineSmall = 1.33;
  static const double letterSpacingHeadlineSmall = 0;

  static const double fontSizeBodyLarge = 16;
  static const double lineHeightBodyLarge = 1.5;
  static const double letterSpacingBodyLarge = 0.15;

  static const double fontSizeBodyMedium = 14;
  static const double lineHeightBodyMedium = 1.43;
  static const double letterSpacingBodyMedium = 0.25;

  static const double fontSizeBodySmall = 12;
  static const double lineHeightBodySmall = 1.33;
  static const double letterSpacingBodySmall = 0.4;

  static const double fontSizeLabelLarge = 14;
  static const double lineHeightLabelLarge = 1.43;
  static const double letterSpacingLabelLarge = 0.1;

  static const double fontSizeLabelMedium = 12;
  static const double lineHeightLabelMedium = 1.33;
  static const double letterSpacingLabelMedium = 0.5;

  static const double fontSizeCardNumber = 20;
  static const double lineHeightCardNumber = 1.2;
  static const double letterSpacingCardNumber = 2;
}
