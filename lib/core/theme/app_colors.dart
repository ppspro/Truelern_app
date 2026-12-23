import 'package:flutter/material.dart';

/// Authoritative color tokens derived directly from Figma MCP inspection
/// File: TrueLern (CiZoTN0EnITFG3e7SFwXrU)
/// Page: Parent(full app)_TrueLern (Canvas 69:2)
/// Exact primary spec: Node 71:3 ("App Icon Launcher" brand spec #0037B1)
abstract final class AppColors {
  // Figma Exact Brand Primary Palette (#0037B1)
  static const Color primary = Color(0xFF0037B1); // Figma Brand Blue #0037b1
  static const Color primaryDark = Color(
    0xFF002B8C,
  ); // Figma Deep Blue (pressed/shading)
  static const Color primaryLight = Color(
    0xFF1E4ED8,
  ); // Figma Bright Blue variant
  static const Color primaryTonal = Color(
    0xFFE0E7FF,
  ); // Primary soft pill / active background

  // Figma Exact Accent Palette (Classes/Timetable & Status)
  static const Color accentCyan = Color(
    0xFF22D3EE,
  ); // Active card pill / highlight
  static const Color accentCyanBg = Color(
    0x1A22D3EE,
  ); // 10% opacity Cyan pill bg
  static const Color accentTeal = Color(0xFF14B8A6); // Schedule / subject pill
  static const Color accentTealBg = Color(
    0x1A14B8A6,
  ); // 10% opacity Teal pill bg
  static const Color accentOrange = Color(
    0xFFF97316,
  ); // Progress / alert accent

  // Figma Exact Canvas & Surface Gradients
  // Dashboard canvas gradient (Node 76:3476): 106.91deg #F3E8FF -> #E0F2FE -> #FFFFFF
  static const Color canvasGradientStart = Color(
    0xFFF3E8FF,
  ); // Soft lavender top-left
  static const Color canvasGradientMid = Color(0xFFE0F2FE); // Soft sky blue mid
  static const Color canvasGradientEnd = Color(
    0xFFFFFFFF,
  ); // Pure white bottom-right
  static const List<Color> canvasGradient = [
    canvasGradientStart,
    canvasGradientMid,
    canvasGradientEnd,
  ];

  // Frosted Glassmorphism Surfaces
  static const Color surfaceGlass = Color(
    0xCCFAF8FF,
  ); // rgba(250, 248, 255, 0.8)
  static const Color surfaceGlassBorder = Color(
    0x80FFFFFF,
  ); // rgba(255, 255, 255, 0.5)

  // Standard Surfaces
  static const Color background = Color(
    0xFFFAF8FF,
  ); // Figma Parent Canvas background
  static const Color surface = Color(0xFFFFFFFF); // Pure White Card Surface
  static const Color surfaceSecondary = Color(
    0xFFF1F5F9,
  ); // Secondary Pill / Filter Surface
  static const Color surfaceElevated = Color(0xFFFFFFFF);

  // Backward compatibility / dark slate surfaces
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);

  // Dividers & Borders
  static const Color border = Color(0xFFE2E8F0); // Subtle Border / Divider
  static const Color borderMedium = Color(0xFFCBD5E1);
  static const Color borderLight = Color(0xFFF1F5F9);

  // Text Hierarchy (Hanken Grotesk / Be Vietnam Pro colors)
  static const Color textPrimary = Color(
    0xFF0F172A,
  ); // High-contrast headline / body
  static const Color textSecondary = Color(0xFF475569); // Subtitles / metadata
  static const Color textMuted = Color(
    0xFF94A3B8,
  ); // Placeholders / inactive labels
  static const Color textDisabled = Color(0xFFCBD5E1);
  static const Color textInverse = Color(
    0xFFFFFFFF,
  ); // Pure white on primary surfaces

  // Semantic Status: Success / Present
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF059669);
  static const Color successBg = Color(0xFFECFDF5);

  // Semantic Status: Warning / Pending
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFFFBEB);

  // Semantic Status: Error / Overdue / Absent
  static const Color error = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEF2F2);

  // Bottom Navigation Bar
  static const Color navBackground = Color(0xFFFFFFFF);
  static const Color navActive = Color(0xFF0037B1);
  static const Color navInactive = Color(0xFF94A3B8);
}

/// Consistent dark-mode color tokens used only when dark mode is enabled.
abstract final class AppDarkColors {
  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryForeground = Color(0xFF60A5FA);
  static const Color primaryContainer = Color(0xFF1E3A8A);
  static const Color primaryTonal = Color(0xFF1E293B);

  static const Color background = Color(0xFF0B1120);
  static const Color surface = Color(0xFF151E32);
  static const Color surfaceSecondary = Color(0xFF1E293B);
  static const Color surfaceSubtle = Color(0xFF1A243B);
  static const Color surfaceElevated = Color(0xFF1C2740);
  static const Color surfaceGlass = Color(0xE6131B2E);
  static const Color surfaceGlassBorder = Color(0xFF2B3954);
  static const Color drawerSurface = Color(0xFF111827);

  static const List<Color> canvasGradient = [
    Color(0xFF0F172A),
    Color(0xFF111C33),
    Color(0xFF090E1A),
  ];

  static const List<Color> softCanvasGradient = [
    Color(0xFF0F172A),
    Color(0xFF0B1120),
  ];

  static const Color border = Color(0xFF2B3954);
  static const Color borderMedium = Color(0xFF3B4A6B);
  static const Color borderLight = Color(0xFF23304A);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDisabled = Color(0xFF64748B);

  static const Color success = Color(0xFF34D399);
  static const Color successBg = Color(0x2610B981);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningBg = Color(0x26F59E0B);
  static const Color error = Color(0xFFF87171);
  static const Color errorBg = Color(0x26EF4444);
  static const Color infoBg = Color(0x263B82F6);

  static const Color navBackground = Color(0xE6131B2E);
  static const Color navActive = Color(0xFF60A5FA);
  static const Color navInactive = Color(0xFF94A3B8);
}

/// Theme extension providing exact light tokens when light mode is active
/// and consistent dark tokens when dark mode is enabled.
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.surfaceSubtle,
    required this.surfaceGlass,
    required this.border,
    required this.borderMedium,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brandForeground,
    required this.canvasGradient,
    required this.navBackground,
    required this.navActive,
    required this.navInactive,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color surfaceSubtle;
  final Color surfaceGlass;
  final Color border;
  final Color borderMedium;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color brandForeground;
  final List<Color> canvasGradient;
  final Color navBackground;
  final Color navActive;
  final Color navInactive;

  static const AppThemeColors light = AppThemeColors(
    isDark: false,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceSecondary: AppColors.surfaceSecondary,
    surfaceSubtle: Color(0xFFF7F9FC),
    surfaceGlass: AppColors.surfaceGlass,
    border: AppColors.border,
    borderMedium: AppColors.borderMedium,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    brandForeground: AppColors.primary,
    canvasGradient: AppColors.canvasGradient,
    navBackground: AppColors.surfaceGlass,
    navActive: AppColors.navActive,
    navInactive: AppColors.navInactive,
  );

  static const AppThemeColors dark = AppThemeColors(
    isDark: true,
    background: AppDarkColors.background,
    surface: AppDarkColors.surface,
    surfaceSecondary: AppDarkColors.surfaceSecondary,
    surfaceSubtle: AppDarkColors.surfaceSubtle,
    surfaceGlass: AppDarkColors.surfaceGlass,
    border: AppDarkColors.border,
    borderMedium: AppDarkColors.borderMedium,
    textPrimary: AppDarkColors.textPrimary,
    textSecondary: AppDarkColors.textSecondary,
    textMuted: AppDarkColors.textMuted,
    brandForeground: AppDarkColors.primaryForeground,
    canvasGradient: AppDarkColors.canvasGradient,
    navBackground: AppDarkColors.navBackground,
    navActive: AppDarkColors.navActive,
    navInactive: AppDarkColors.navInactive,
  );

  static AppThemeColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppThemeColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppThemeColors copyWith({
    bool? isDark,
    Color? background,
    Color? surface,
    Color? surfaceSecondary,
    Color? surfaceSubtle,
    Color? surfaceGlass,
    Color? border,
    Color? borderMedium,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brandForeground,
    List<Color>? canvasGradient,
    Color? navBackground,
    Color? navActive,
    Color? navInactive,
  }) {
    return AppThemeColors(
      isDark: isDark ?? this.isDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceGlass: surfaceGlass ?? this.surfaceGlass,
      border: border ?? this.border,
      borderMedium: borderMedium ?? this.borderMedium,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brandForeground: brandForeground ?? this.brandForeground,
      canvasGradient: canvasGradient ?? this.canvasGradient,
      navBackground: navBackground ?? this.navBackground,
      navActive: navActive ?? this.navActive,
      navInactive: navInactive ?? this.navInactive,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return t < 0.5 ? this : other;
  }
}

/// Convenience helpers to preserve exact light-mode colors while cleanly
/// adapting colors when dark mode is enabled.
extension AppThemeContextX on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  AppThemeColors get appColors => AppThemeColors.of(this);
  Color themed(Color light, Color dark) => isDarkMode ? dark : light;
  List<Color> themedColors(List<Color> light, List<Color> dark) =>
      isDarkMode ? dark : light;
}
