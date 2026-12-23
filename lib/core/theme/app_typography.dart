import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// The shared type scale used by the reference Truelern application.
///
/// Keep screen-specific text on these semantic styles (or copyWith them)
/// instead of introducing a new font size for each screen. This keeps titles,
/// cards, forms, buttons, and metadata visually consistent across the app.
abstract final class AppTypography {
  // Display / hero headings.
  static TextStyle get displayLarge => GoogleFonts.hankenGrotesk(
    fontSize: 32.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.75,
    height: 1.15,
    color: AppColors.textPrimary,
  );

  static TextStyle get displayMedium => GoogleFonts.hankenGrotesk(
    fontSize: 28.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.18,
    color: AppColors.textPrimary,
  );

  // Metric numerals (tabular figures prevent jitter on refresh).
  static TextStyle get metric => GoogleFonts.hankenGrotesk(
    fontSize: 26.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.05,
    fontFeatures: const [FontFeature.tabularFigures()],
    color: AppColors.textPrimary,
  );

  // Screen titles / app bar titles.
  static TextStyle get titleLarge => GoogleFonts.hankenGrotesk(
    fontSize: 21.5,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  // Section headings / card titles.
  static TextStyle get titleMedium => GoogleFonts.hankenGrotesk(
    fontSize: 17.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  // Subtitles / card subheaders.
  static TextStyle get titleSmall => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  // Body copy.
  static TextStyle get bodyLarge => GoogleFonts.hankenGrotesk(
    fontSize: 17.0,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodyMedium => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    height: 1.42,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodyMediumEmphasis => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w500,
    height: 1.42,
    color: AppColors.textPrimary,
  );

  // Captions and metadata.
  static TextStyle get bodySmall => GoogleFonts.hankenGrotesk(
    fontSize: 13.0,
    fontWeight: FontWeight.w500,
    height: 1.33,
    color: AppColors.textMuted,
  );

  // Pills, chips, badges, and navigation labels.
  static TextStyle get labelLarge => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  static TextStyle get labelMedium => GoogleFonts.hankenGrotesk(
    fontSize: 13.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  static TextStyle get labelSmall => GoogleFonts.hankenGrotesk(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.3,
    color: AppColors.textSecondary,
  );

  // Primary buttons.
  static TextStyle get buttonText => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: AppColors.textInverse,
  );

  // Form labels and values.
  static TextStyle get inputLabel => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static TextStyle get inputText => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle get inputHint => GoogleFonts.hankenGrotesk(
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );
}
