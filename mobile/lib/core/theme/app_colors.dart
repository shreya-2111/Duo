import 'package:flutter/material.dart';

class DuoLightColors {
  DuoLightColors._();

  static const Color primary = Color(0xFF245B45);
  static const Color deepGreen = Color(0xFF173D30);
  static const Color background = Color(0xFFF8F7F1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color secondarySurface = Color(0xFFE8EFE9);
  static const Color elevatedSurface = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFC49A4A);
  static const Color textPrimary = Color(0xFF202923);
  static const Color textSecondary = Color(0xFF858B87);
  static const Color textMuted = Color(0xFF9AA09C);
  static const Color expense = Color(0xFFC65C56);
  static const Color income = Color(0xFF31815B);
  static const Color divider = Color(0xFFE5E7E2);
}

class DuoDarkColors {
  DuoDarkColors._();

  static const Color primary = Color(0xFF79B99A);
  static const Color deepGreen = Color(0xFF173D30);
  static const Color background = Color(0xFF121814);
  static const Color surface = Color(0xFF1B241F);
  static const Color secondarySurface = Color(0xFF25332B);
  static const Color elevatedSurface = Color(0xFF2B3931);
  static const Color accent = Color(0xFFD5B66F);
  static const Color textPrimary = Color(0xFFF2F5F1);
  static const Color textSecondary = Color(0xFFA4AEA7);
  static const Color textMuted = Color(0xFF7D8880);
  static const Color expense = Color(0xFFE47C75);
  static const Color income = Color(0xFF79C99B);
  static const Color divider = Color(0xFF35433A);
}

/// Theme-aware color tokens accessible via `context.duoColors` or
/// `DuoPalette.of(context)`.
class DuoPalette extends ThemeExtension<DuoPalette> {
  final Color primary;
  final Color deepGreen;
  final Color background;
  final Color surface;
  final Color secondarySurface;
  final Color elevatedSurface;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color expense;
  final Color income;
  final Color divider;
  final bool isDark;

  const DuoPalette({
    required this.primary,
    required this.deepGreen,
    required this.background,
    required this.surface,
    required this.secondarySurface,
    required this.elevatedSurface,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.expense,
    required this.income,
    required this.divider,
    required this.isDark,
  });

  static const DuoPalette light = DuoPalette(
    primary: DuoLightColors.primary,
    deepGreen: DuoLightColors.deepGreen,
    background: DuoLightColors.background,
    surface: DuoLightColors.surface,
    secondarySurface: DuoLightColors.secondarySurface,
    elevatedSurface: DuoLightColors.elevatedSurface,
    accent: DuoLightColors.accent,
    textPrimary: DuoLightColors.textPrimary,
    textSecondary: DuoLightColors.textSecondary,
    textMuted: DuoLightColors.textMuted,
    expense: DuoLightColors.expense,
    income: DuoLightColors.income,
    divider: DuoLightColors.divider,
    isDark: false,
  );

  static const DuoPalette dark = DuoPalette(
    primary: DuoDarkColors.primary,
    deepGreen: DuoDarkColors.deepGreen,
    background: DuoDarkColors.background,
    surface: DuoDarkColors.surface,
    secondarySurface: DuoDarkColors.secondarySurface,
    elevatedSurface: DuoDarkColors.elevatedSurface,
    accent: DuoDarkColors.accent,
    textPrimary: DuoDarkColors.textPrimary,
    textSecondary: DuoDarkColors.textSecondary,
    textMuted: DuoDarkColors.textMuted,
    expense: DuoDarkColors.expense,
    income: DuoDarkColors.income,
    divider: DuoDarkColors.divider,
    isDark: true,
  );

  List<BoxShadow> get subtleShadow => isDark
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ]
      : [
          BoxShadow(
            color: primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ];

  static DuoPalette of(BuildContext context) {
    return Theme.of(context).extension<DuoPalette>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  DuoPalette copyWith({
    Color? primary,
    Color? deepGreen,
    Color? background,
    Color? surface,
    Color? secondarySurface,
    Color? elevatedSurface,
    Color? accent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? expense,
    Color? income,
    Color? divider,
    bool? isDark,
  }) {
    return DuoPalette(
      primary: primary ?? this.primary,
      deepGreen: deepGreen ?? this.deepGreen,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      secondarySurface: secondarySurface ?? this.secondarySurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      accent: accent ?? this.accent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      expense: expense ?? this.expense,
      income: income ?? this.income,
      divider: divider ?? this.divider,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  DuoPalette lerp(ThemeExtension<DuoPalette>? other, double t) {
    if (other is! DuoPalette) return this;
    return DuoPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      deepGreen: Color.lerp(deepGreen, other.deepGreen, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      secondarySurface: Color.lerp(secondarySurface, other.secondarySurface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      income: Color.lerp(income, other.income, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension DuoPaletteContext on BuildContext {
  DuoPalette get duoColors => DuoPalette.of(this);
}
