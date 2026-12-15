// lib/utils/app_typography.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String _fontGeist = 'Geist';
  static const String _fontMono = 'SplineSansMono';

  // ===========================================================================
  // DISPLAY & HEADLINE STYLES (GEIST)
  // ===========================================================================
  static const TextStyle displayLg = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 44,
    fontWeight: FontWeight.w700,
    height: 48 / 44,
    letterSpacing: -0.5,
    color: AppColors.onSurface,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle displayLgMobile = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 38 / 32,
    letterSpacing: -0.5,
    color: AppColors.onSurface,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 34,
    fontWeight: FontWeight.w700,
    height: 40 / 34,
    letterSpacing: -0.25,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineLgMobile = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 30 / 24,
    letterSpacing: -0.25,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28 / 20,
    letterSpacing: -0.15,
    color: AppColors.onSurface,
  );

  // ===========================================================================
  // TITLE & BODY STYLES (GEIST)
  // ===========================================================================
  static const TextStyle titleLg = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
    letterSpacing: 0,
    color: AppColors.onSurface,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
    letterSpacing: 0,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: 0,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0,
    color: AppColors.onSurfaceVariant,
  );

  // ===========================================================================
  // LABEL & MONOSPACE STYLES
  // ===========================================================================
  static const TextStyle labelLg = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    letterSpacing: 0.1,
    color: AppColors.onSurface,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.2,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: _fontGeist,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 14 / 11,
    letterSpacing: 0.4,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle monoMd = TextStyle(
    fontFamily: _fontMono,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 18 / 13,
    letterSpacing: 0,
    color: AppColors.onSurfaceVariant,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ===========================================================================
  // MATERIAL 3 TEXT THEME MAPPING
  // ===========================================================================
  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLgMobile,
    headlineLarge: headlineLgMobile,
    headlineMedium: headlineMd,
    titleLarge: titleLg,
    titleMedium: titleMd,
    bodyLarge: bodyLg,
    bodyMedium: bodyMd,
    labelLarge: labelLg,
    labelMedium: labelMd,
    labelSmall: labelSm,
  );
}

/// Extension praktis untuk memaksa angka sejajar (tabular-nums)
extension TabularTextStyle on TextStyle {
  TextStyle get tabular => copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}