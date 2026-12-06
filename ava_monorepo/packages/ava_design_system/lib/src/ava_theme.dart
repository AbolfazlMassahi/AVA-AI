import 'package:flutter/material.dart';

/// Official AVA AI V2.0 (HooshAban) Design Tokens
/// Extracted from the official visual blueprint with dark obsidian-violet default
/// and WCAG AA compliant light mode toggle.
abstract final class AvaColors {
  // Dark Obsidian-Violet Default (60-30-10 discipline)
  static const Color darkBackground = Color(0xFF070B19);
  static const Color darkSurface = Color(0xFF10172E);
  static const Color darkSurfaceElevated = Color(0xFF172040);
  static const Color darkBorder = Color(0xFF28345E);
  static const Color darkForeground = Color(0xFFF1F5F9);
  static const Color darkMuted = Color(0xFF94A3B8);

  // Brand Accents (10% budget)
  static const Color primaryViolet = Color(0xFF7C3AED);
  static const Color primaryVioletLight = Color(0xFF8B5CF6);
  static const Color accentCyan = Color(0xFF22D3EE);
  static const Color accentCyanDark = Color(0xFF0891B2);

  // Light Mode Tokens
  static const Color lightBackground = Color(0xFFF5F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEEF2FB);
  static const Color lightBorder = Color(0xFFDCE3F2);
  static const Color lightForeground = Color(0xFF0F172A);
  static const Color lightMuted = Color(0xFF475569);

  // Semantic State Colors (always paired with icon + text label)
  static const Color nominalGreen = Color(0xFF16A34A);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color alertCrimson = Color(0xFFDC2626);
}

abstract final class AvaTheme {
  static const String persianFontFamily = 'Vazirmatn';
  static const String latinFontFamily = 'PlusJakartaSans';
  static const String monoFontFamily = 'JetBrainsMono';

  static ThemeData dark() {
    const colorScheme = ColorScheme.dark(
      surface: AvaColors.darkSurface,
      primary: AvaColors.primaryVioletLight,
      secondary: AvaColors.accentCyan,
      error: AvaColors.alertCrimson,
      onSurface: AvaColors.darkForeground,
      onPrimary: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AvaColors.darkBackground,
      fontFamily: persianFontFamily,
      fontFamilyFallback: const [latinFontFamily],
      appBarTheme: const AppBarTheme(
        backgroundColor: AvaColors.darkBackground,
        foregroundColor: AvaColors.darkForeground,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: AvaColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AvaColors.darkBorder, width: 1),
        ),
      ),
      dividerColor: AvaColors.darkBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AvaColors.darkSurfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AvaColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AvaColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AvaColors.accentCyan, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      surface: AvaColors.lightSurface,
      primary: AvaColors.primaryViolet,
      secondary: AvaColors.accentCyanDark,
      error: AvaColors.alertCrimson,
      onSurface: AvaColors.lightForeground,
      onPrimary: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AvaColors.lightBackground,
      fontFamily: persianFontFamily,
      fontFamilyFallback: const [latinFontFamily],
      appBarTheme: const AppBarTheme(
        backgroundColor: AvaColors.lightBackground,
        foregroundColor: AvaColors.lightForeground,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardTheme(
        color: AvaColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AvaColors.lightBorder, width: 1),
        ),
      ),
      dividerColor: AvaColors.lightBorder,
    );
  }
}
