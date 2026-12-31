import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'dark_theme.dart';
import 'light_theme.dart';
export 'app_colors.dart';
export 'app_typography.dart';
export 'dark_theme.dart';
export 'light_theme.dart';
export 'theme_controller.dart';

/// Legacy static color aliases kept for backward compatibility.
/// Prefer `context.duoColors` (or `DuoPalette.of(context)`) for theme-reactive
/// light/dark colors.
class DuoColors {
  static const Color primary = DuoLightColors.primary;
  static const Color primaryDark = DuoLightColors.deepGreen;
  static const Color deepForest = DuoLightColors.deepGreen;
  static const Color primaryLight = DuoLightColors.income;

  static const Color background = DuoLightColors.background;
  static const Color surface = DuoLightColors.surface;
  static const Color sage = Color(0xFFA7B5A0);
  static const Color sageSurface = DuoLightColors.secondarySurface;
  static const Color softMint = DuoLightColors.secondarySurface;
  static const Color gold = DuoLightColors.accent;
  static const Color goldSurface = Color(0xFFF6F0E4);

  static const Color textPrimary = DuoLightColors.textPrimary;
  static const Color textSecondary = DuoLightColors.textSecondary;
  static const Color textMuted = DuoLightColors.textMuted;
  static const Color border = DuoLightColors.divider;

  static const Color incomeGreen = DuoLightColors.income;
  static const Color success = DuoLightColors.income;
  static const Color warning80 = DuoLightColors.accent;
  static const Color limit100 = DuoLightColors.accent;
  static const Color expenseRed = DuoLightColors.expense;
  static const Color overBudget = DuoLightColors.expense;

  static const Color priorityHigh = DuoLightColors.expense;
  static const Color priorityMedium = DuoLightColors.accent;
  static const Color priorityLow = DuoLightColors.income;

  static List<BoxShadow> get subtleShadow => DuoPalette.light.subtleShadow;
}

class AppTheme {
  static ThemeData get lightTheme => LightTheme.theme;
  static ThemeData get darkTheme => DarkTheme.theme;
}
