import 'package:flutter/material.dart';
import 'app_typography.dart';
export 'app_typography.dart';

class DuoColors {
  // Brand Design Tokens: Modern Finance – Forest Green
  static const Color primary = Color(0xFF244A3C); // Primary Forest Green
  static const Color primaryDark = Color(0xFF1A372C);
  static const Color deepForest = Color(0xFF1A372C);
  static const Color primaryLight = Color(0xFF3A6A57);

  static const Color background = Color(0xFFF5F3EB); // Warm Ivory
  static const Color surface = Color(0xFFFFFFFF); // Pure White Cards
  static const Color sage = Color(0xFFA7B5A0); // Secondary Sage Green
  static const Color sageSurface = Color(0xFFEAECE4); // Soft Sage/Ivory tint
  static const Color softMint = Color(0xFFEAECE4); // Soft Sage/Ivory surface alias
  static const Color gold = Color(0xFFC6A46C); // Accent Muted Gold
  static const Color goldSurface = Color(0xFFF6F0E4); // Soft Gold tint

  // Text Tokens
  static const Color textPrimary = Color(0xFF292D29);
  static const Color textSecondary = Color(0xFF647466);
  static const Color textMuted = Color(0xFF8C978E);
  static const Color border = Color(0xFFE6E3DA);

  // Accents & Alerts (Refined Natural Palette)
  static const Color success = Color(0xFF2E6F4E);
  static const Color warning80 = Color(0xFFC68B2C);
  static const Color limit100 = Color(0xFFD97706);
  static const Color overBudget = Color(0xFFC2413B);

  // Priority Colors
  static const Color priorityHigh = Color(0xFFC2413B);
  static const Color priorityMedium = Color(0xFFC6A46C);
  static const Color priorityLow = Color(0xFF5A7D6C);

  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.05),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: DuoTypography.bodyFont,
      textTheme: DuoTypography.textTheme,
      primaryColor: DuoColors.primary,
      scaffoldBackgroundColor: DuoColors.background,
      colorScheme: const ColorScheme.light(
        primary: DuoColors.primary,
        secondary: DuoColors.sage,
        tertiary: DuoColors.gold,
        surface: DuoColors.surface,
        onPrimary: Colors.white,
        onSurface: DuoColors.textPrimary,
        error: DuoColors.overBudget,
        outline: DuoColors.border,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: DuoColors.background,
        foregroundColor: DuoColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: DuoColors.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: DuoTypography.displayFont,
          color: DuoColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: DuoColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: DuoColors.border, width: 1.0),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DuoColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: DuoTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DuoColors.primary,
          side: const BorderSide(color: DuoColors.primary, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: DuoTypography.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DuoColors.primary,
          textStyle: DuoTypography.button,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: DuoColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DuoColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DuoColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DuoColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DuoColors.overBudget),
        ),
        hintStyle: DuoTypography.body.copyWith(color: DuoColors.textMuted),
        labelStyle: DuoTypography.body.copyWith(color: DuoColors.textSecondary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: DuoColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: DuoTypography.sectionTitle,
        contentTextStyle: DuoTypography.body.copyWith(color: DuoColors.textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: DuoColors.primary,
        contentTextStyle: DuoTypography.body.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: DuoColors.border,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DuoColors.primary,
        linearTrackColor: DuoColors.sageSurface,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: DuoColors.primary,
        unselectedItemColor: DuoColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
