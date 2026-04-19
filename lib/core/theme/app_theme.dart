import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_size.dart';

export 'app_size.dart';

/// App color palette derived from the I Was There logo.
///
/// Logo: green location pin (#0D9488). Vibrant, minimal; warm off-white and
/// warmer dark backgrounds; warm grays. Secondary (amber) for accent.
abstract class AppColors {
  // --- Brand (from logo) ---
  /// Primary brand: logo green. Use for CTAs, selected states, key UI.
  static const Color primary = Color(0xFF0D9488);
  /// Lighter teal for subtle backgrounds (e.g. selected chip, highlight).
  static const Color primaryLight = Color(0xFF14B8A6);
  /// Very light green tint for large areas (e.g. onboarding hero background).
  static const Color primaryTint = Color(0xFFF0FDFA);
  /// On primary: text and icons on primary buttons/surfaces.
  static const Color onPrimary = Color(0xFFFFFFFF);
  /// Second brand color: vibrant accent (links, secondary CTAs).
  static const Color secondary = Color(0xFFF59E0B);
  /// On secondary: text and icons on secondary surfaces (e.g. amber button).
  static const Color onSecondary = Color(0xFF1C1917);

  // --- Backgrounds ---
  /// Light mode scaffold: warm off-white.
  static const Color bgWarmLight = Color(0xFFFDFCFB);
  /// Dark mode scaffold: warmer dark.
  static const Color bgDarkGray = Color(0xFF1C1917);
  /// Dark cards/sheets (e.g. add-edit place).
  static const Color cardDark = Color(0xFF292524);
  /// Darkest background (headers, full-screen dark).
  static const Color backgroundDark = Color(0xFF1A1612);

  // --- Neutrals (warm grays for dots, borders, secondary text) ---
  /// Inactive/empty state (e.g. calendar dot), borders — light mode.
  static const Color neutralDot = Color(0xFFE7E5E4);
  /// Inactive/empty state, secondary text — dark mode.
  static const Color neutralDotDark = Color(0xFF78716C);
  /// Primary text on light surface.
  static const Color onSurfaceLight = Color(0xFF1C1917);
  /// Primary text on dark surface.
  static const Color onSurfaceDark = Color(0xFFE7E5E4);
  /// Secondary/muted text — light mode.
  static const Color onSurfaceVariantLight = Color(0xFF57534E);
  /// Secondary/muted text — dark mode.
  static const Color onSurfaceVariantDark = Color(0xFFA8A29E);

  // --- Semantic ---
  /// Success (e.g. “present”, sync success). Same as primary.
  static const Color success = Color(0xFF0D9488);
  /// History calendar: streak fill when day is synced to Google Calendar.
  static const Color calendarSynced = Color(0xFF22C55E);
  /// Error/destructive.
  static const Color error = Color(0xFFB91C1C);
}

ThemeData buildAppTheme({required bool isDark}) {
  final colorScheme = isDark
      ? ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.secondary,
          onSecondary: AppColors.onSecondary,
          surface: AppColors.bgDarkGray,
          onSurface: AppColors.onSurfaceDark,
          onSurfaceVariant: AppColors.onSurfaceVariantDark,
        )
      : ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.secondary,
          onSecondary: AppColors.onSecondary,
          surface: AppColors.bgWarmLight,
          onSurface: AppColors.onSurfaceLight,
          onSurfaceVariant: AppColors.onSurfaceVariantLight,
        );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: isDark
        ? AppColors.bgDarkGray
        : AppColors.bgWarmLight,
    fontFamily: GoogleFonts.inter().fontFamily,
    textTheme: GoogleFonts.interTextTheme(),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: AppSize.elevationNone,
      backgroundColor: Colors.transparent,
      elevation: AppSize.elevationNone,
      titleTextStyle: GoogleFonts.inter(
        fontSize: AppSize.fontTitle,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.onSurfaceDark : AppColors.onSurfaceLight,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: AppSize.elevationNone,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSize.radiusCard)),
      color: isDark
          ? AppColors.cardDark.withValues(alpha: 0.4)
          : Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark
          ? AppColors.neutralDotDark.withValues(alpha: 0.4)
          : AppColors.neutralDot.withValues(alpha: 0.5),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSize.radiusL)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSize.radiusL),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSize.radiusL),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: AppSize.borderWidth,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSize.spacingL,
        vertical: AppSize.spacingInputVertical,
      ),
      hintStyle: TextStyle(
        color: isDark ? AppColors.onSurfaceVariantDark : AppColors.onSurfaceVariantLight,
        fontSize: AppSize.fontTitle,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      elevation: AppSize.elevationFab,
    ),
  );
}
