// lib/utils/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ===========================================================================
  // BRAND & ACCENT TOKENS
  // ===========================================================================
  static const Color claudeOrange = Color(0xFFD97757);
  static const Color claudeOrangeTint = Color(0xFFFFEDE8);
  static const Color onClaudeOrange = Color(0xFF390B00);

  static const Color kaabaGold = Color(0xFFC89B3C);
  static const Color kaabaGoldTint = Color(0xFFFFEFD6);
  static const Color onKaabaGold = Color(0xFF261900);

  // ===========================================================================
  // LIGHT THEME PALETTE (ALABASTER & TERRACOTTA)
  // ===========================================================================
  static const Color primary = Color(0xFF99462A);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFD97757);
  static const Color onPrimaryContainer = Color(0xFF390B00);

  static const Color secondary = Color(0xFF805345);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFFC4B2);
  static const Color onSecondaryContainer = Color(0xFF541400);

  static const Color tertiary = Color(0xFF7B5900);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFFFDEA4);
  static const Color onTertiaryContainer = Color(0xFF261900);

  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Surfaces & Alabaster Tiers
  static const Color background = Color(0xFFFBF9F5);
  static const Color onBackground = Color(0xFF1B1C1A);
  static const Color surface = Color(0xFFFBF9F5);
  static const Color surfaceDim = Color(0xFFDBDAD6);
  static const Color surfaceBright = Color(0xFFFBF9F5);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F3EF);
  static const Color surfaceContainer = Color(0xFFEFEEEA);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E4);
  static const Color surfaceContainerHighest = Color(0xFFE4E2DE);

  static const Color onSurface = Color(0xFF1B1C1A);
  static const Color surfaceVariant = Color(0xFFF8DDD5);
  static const Color onSurfaceVariant = Color(0xFF55433D);

  // Outlines & Inverse
  static const Color outline = Color(0xFF88726C);
  static const Color outlineVariant = Color(0xFFDBC1B9);
  static const Color inverseSurface = Color(0xFF30312E);
  static const Color inverseOnSurface = Color(0xFFF2F0ED);
  static const Color inversePrimary = Color(0xFFFFB59E);

  // ===========================================================================
  // MATERIAL 3 COLOR SCHEME
  // ===========================================================================
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onSecondaryContainer,
    tertiary: tertiary,
    onTertiary: onTertiary,
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer,
    error: error,
    onError: onError,
    errorContainer: errorContainer,
    onErrorContainer: onErrorContainer,
    surface: surface,
    onSurface: onSurface,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outlineVariant,
    inverseSurface: inverseSurface,
    onInverseSurface: inverseOnSurface,
    inversePrimary: inversePrimary,
  );
}