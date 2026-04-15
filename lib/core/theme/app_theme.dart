import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

import "package:playbondhu/core/constants/app_constants.dart";

/// PlayBondhu design tokens: dark shell, green primary, amber accents.
abstract final class AppTheme {
  static const Color primaryGreen = Color(0xFF22C55E);
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color accentAmber = Color(0xFFF59E0B);

  static ThemeData get dark {
    final baseScheme = ColorScheme.dark(
      primary: primaryGreen,
      onPrimary: Color(0xFF052E16),
      secondary: accentAmber,
      onSecondary: Color(0xFF451A03),
      surface: cardDark,
      onSurface: Color(0xFFF8FAFC),
      error: Color(0xFFEF4444),
      onError: Color(0xFF450A0A),
    );

    final syne = GoogleFonts.syneTextTheme();
    final dmSans = GoogleFonts.dmSansTextTheme();

    final textTheme = TextTheme(
      displayLarge: syne.displayLarge?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: syne.displayMedium?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      displaySmall: syne.displaySmall?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      headlineLarge: syne.headlineLarge?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: syne.headlineMedium?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: syne.headlineSmall?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: syne.titleLarge?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: syne.titleMedium?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: syne.titleSmall?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: dmSans.bodyLarge?.copyWith(color: baseScheme.onSurface),
      bodyMedium: dmSans.bodyMedium?.copyWith(color: baseScheme.onSurface),
      bodySmall: dmSans.bodySmall?.copyWith(
        color: baseScheme.onSurface.withValues(alpha: 0.72),
      ),
      labelLarge: dmSans.labelLarge?.copyWith(
        color: baseScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: dmSans.labelMedium?.copyWith(
        color: baseScheme.onSurface.withValues(alpha: 0.8),
      ),
      labelSmall: dmSans.labelSmall?.copyWith(
        color: baseScheme.onSurface.withValues(alpha: 0.64),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: backgroundDark,
      cardColor: cardDark,
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundDark,
        foregroundColor: baseScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: DividerThemeData(
        color: baseScheme.onSurface.withValues(alpha: 0.08),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(
            color: baseScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(
            color: baseScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: primaryGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Color(0xFF052E16),
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryGreen),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: baseScheme.onSurface,
          side: BorderSide(color: baseScheme.onSurface.withValues(alpha: 0.2)),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Color(0xFF052E16),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardDark,
        contentTextStyle: textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: textTheme,
 );
  }
}
