// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  // ===========================================================================
  // SPACING & RADIUS TOKENS
  // ===========================================================================
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 20.0;
  static const double space2xl = 24.0;
  static const double spaceSection = 32.0;

  static const double radiusSm = 6.0;
  static const double radiusDefault = 10.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0; // Card & baris jadwal salat
  static const double radiusXl = 24.0; // Hero countdown card & bottom nav
  static const double radiusFull = 9999.0; // Badge WIB & dial kompas

  // ===========================================================================
  // MOTION & ANIMATION CURVES
  // ===========================================================================
  static const Duration stateChangeDuration = Duration(milliseconds: 120);
  static const Curve stateChangeCurve = Curves.easeOut;

  static const Duration needleSettleDuration = Duration(milliseconds: 320);
  static const Curve needleSettleCurve = Cubic(0.22, 1.0, 0.36, 1.0);

  static const Duration surfaceEnterDuration = Duration(milliseconds: 240);
  static const Curve surfaceEnterCurve = Cubic(0.2, 0.0, 0.0, 1.0);

  // ===========================================================================
  // MAIN LIGHT THEME
  // ===========================================================================
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: AppColors.lightColorScheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: AppTypography.textTheme,

      // AppBar bersih tanpa bayangan di atas kanvas alabaster
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.onBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.headlineMd,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),

      // Tonal layering card tanpa drop shadow berat (menggunakan hairline outline)
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
      ),

      // Tombol utama (Claude Orange / Terracotta)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.claudeOrange,
          foregroundColor: AppColors.onClaudeOrange,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: AppTypography.labelLg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
        ),
      ),

      // Bottom Navigation Bar (Qibla & Prayer Times)
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceContainerLow,
        elevation: 0,
        height: 72,
        indicatorColor: AppColors.claudeOrangeTint,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.labelMd.copyWith(color: AppColors.primary);
          }
          return AppTypography.labelMd;
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primary, size: 24);
          }
          return const IconThemeData(
            color: AppColors.onSurfaceVariant,
            size: 24,
          );
        }),
      ),

      dividerTheme: DividerThemeData(
        color: AppColors.outlineVariant.withValues(alpha: 0.4),
        thickness: 1,
        space: 1,
      ),
    );
  }
}