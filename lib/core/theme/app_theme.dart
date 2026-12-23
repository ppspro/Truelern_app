import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../storage/theme_preference_storage.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_motion.dart';
import 'app_typography.dart';

/// Centralized application theme configuration wired to Figma exact tokens.
abstract final class AppTheme {
  /// Primary Light Theme derived from Figma MCP audit.
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.textInverse,
      secondary: AppColors.accentCyan,
      onSecondary: AppColors.textInverse,
      error: AppColors.error,
      onError: AppColors.textInverse,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      outline: AppColors.border,
      outlineVariant: AppColors.borderMedium,
    );

    final baseTextTheme = GoogleFonts.hankenGroteskTextTheme();

    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      extensions: const [AppThemeColors.light],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: SmoothPageTransitionsBuilder(),
          TargetPlatform.linux: SmoothPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        scrolledUnderElevation: 0.0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0.0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadius16,
          side: const BorderSide(color: AppColors.border, width: 1.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textInverse,
          textStyle: AppTypography.buttonText,
          minimumSize: const Size(double.infinity, 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadius12,
          ),
          elevation: 0.0,
          shadowColor: AppColors.primary.withValues(alpha: 0.25),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          textStyle: AppTypography.buttonText.copyWith(
            color: AppColors.primary,
          ),
          minimumSize: const Size(double.infinity, 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadius12,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.space16,
          vertical: AppDimensions.space14,
        ),
        hintStyle: AppTypography.inputHint,
        labelStyle: AppTypography.inputLabel,
        border: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1.0,
        space: 1.0,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: AppTypography.displayLarge,
        displayMedium: AppTypography.displayMedium,
        titleLarge: AppTypography.titleLarge,
        titleMedium: AppTypography.titleMedium,
        titleSmall: AppTypography.titleSmall,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.bodyMedium,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.labelLarge,
        labelMedium: AppTypography.labelMedium,
        labelSmall: AppTypography.labelSmall,
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: AppTypography.titleLarge,
        contentTextStyle: AppTypography.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.textInverse,
          fontWeight: FontWeight.w500,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedLabelStyle: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  /// Dark Theme preserving exact layout, spacing, and typography tokens
  /// while applying a consistent dark palette.
  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppDarkColors.primary,
      onPrimary: AppColors.textInverse,
      secondary: AppColors.accentCyan,
      onSecondary: AppColors.slate900,
      error: AppDarkColors.error,
      onError: AppColors.slate900,
      surface: AppDarkColors.surface,
      onSurface: AppDarkColors.textPrimary,
      outline: AppDarkColors.border,
      outlineVariant: AppDarkColors.borderMedium,
    );

    final baseTextTheme = GoogleFonts.hankenGroteskTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppDarkColors.background,
      extensions: const [AppThemeColors.dark],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: SmoothPageTransitionsBuilder(),
          TargetPlatform.linux: SmoothPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        scrolledUnderElevation: 0.0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        iconTheme: const IconThemeData(color: AppDarkColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppDarkColors.surface,
        elevation: 0.0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadius16,
          side: const BorderSide(color: AppDarkColors.border, width: 1.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppDarkColors.primary,
          foregroundColor: AppColors.textInverse,
          textStyle: AppTypography.buttonText,
          minimumSize: const Size(double.infinity, 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadius12,
          ),
          elevation: 0.0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppDarkColors.primaryForeground,
          side: const BorderSide(
            color: AppDarkColors.primaryForeground,
            width: 1.5,
          ),
          textStyle: AppTypography.buttonText.copyWith(
            color: AppDarkColors.primaryForeground,
          ),
          minimumSize: const Size(double.infinity, 48.0),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadius12,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppDarkColors.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.space16,
          vertical: AppDimensions.space14,
        ),
        hintStyle: AppTypography.inputHint.copyWith(
          color: AppDarkColors.textMuted,
        ),
        labelStyle: AppTypography.inputLabel.copyWith(
          color: AppDarkColors.textSecondary,
        ),
        border: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppDarkColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppDarkColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(
            color: AppDarkColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadius12,
          borderSide: const BorderSide(color: AppDarkColors.error),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppDarkColors.border,
        thickness: 1.0,
        space: 1.0,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: AppTypography.displayLarge.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        displayMedium: AppTypography.displayMedium.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        titleLarge: AppTypography.titleLarge.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        titleMedium: AppTypography.titleMedium.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        titleSmall: AppTypography.titleSmall.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        bodyLarge: AppTypography.bodyLarge.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        bodyMedium: AppTypography.bodyMedium.copyWith(
          color: AppDarkColors.textSecondary,
        ),
        bodySmall: AppTypography.bodySmall.copyWith(
          color: AppDarkColors.textMuted,
        ),
        labelLarge: AppTypography.labelLarge.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        labelMedium: AppTypography.labelMedium.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        labelSmall: AppTypography.labelSmall.copyWith(
          color: AppDarkColors.textSecondary,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppDarkColors.surface,
        titleTextStyle: AppTypography.titleLarge.copyWith(
          color: AppDarkColors.textPrimary,
        ),
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: AppDarkColors.textSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppDarkColors.surfaceSecondary,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: AppDarkColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedLabelStyle: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Manages light/dark [ThemeMode] state and persists changes via [ThemePreferenceStorage].
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    // Load is started by main() before the first frame; this fallback keeps
    // the app deterministic if a platform storage read is unavailable.
    return ThemePreferenceStorage.cachedThemeMode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ThemePreferenceStorage.save(mode);
  }

  Future<void> setDarkMode(bool enabled) async {
    await setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggle() => setDarkMode(state != ThemeMode.dark);
}

/// Global provider for the active [ThemeMode] (defaults to [ThemeMode.light]).
final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// Global provider for application [ThemeData].
final appThemeProvider = Provider<ThemeData>((ref) {
  final mode = ref.watch(themeModeProvider);
  return mode == ThemeMode.dark ? AppTheme.darkTheme : AppTheme.lightTheme;
});
