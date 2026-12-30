import 'package:flutter/material.dart';

/// Centralized typography system for Duo.
///
/// Uses strictly two locally bundled Google Font families:
/// - [displayFont] (`Manrope`): Headings, page/section titles, large financial
///   amounts, monthly budget values, and key numerical statistics.
/// - [bodyFont] (`DMSans`): Body copy, buttons, navigation labels, form labels,
///   inputs, descriptions, transaction/task details, and secondary info.
class DuoTypography {
  DuoTypography._();

  static const String displayFont = 'Manrope';
  static const String bodyFont = 'DMSans';

  // Color constants matched to DuoColors to avoid circular imports.
  static const Color _primaryText = Color(0xFF292D29);
  static const Color _secondaryText = Color(0xFF647466);

  // ---------------------------------------------------------------------------
  // Manrope — Headings & Financial Figures (400, 500, 600, 700)
  // ---------------------------------------------------------------------------

  /// Display / large financial figures: 32sp Manrope Bold, tabular numerals.
  static const TextStyle financialDisplay = TextStyle(
    fontFamily: displayFont,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: _primaryText,
    letterSpacing: -0.5,
    height: 1.15,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Medium financial / budget amounts: 24sp Manrope Bold, tabular numerals.
  static const TextStyle financialMedium = TextStyle(
    fontFamily: displayFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: _primaryText,
    letterSpacing: -0.3,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Compact numerical / list financial values: 16sp Manrope SemiBold, tabular.
  static const TextStyle financialListAmount = TextStyle(
    fontFamily: displayFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: _primaryText,
    letterSpacing: -0.1,
    height: 1.25,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Key stat number: 18sp Manrope SemiBold, tabular numerals.
  static const TextStyle statValue = TextStyle(
    fontFamily: displayFont,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: _primaryText,
    letterSpacing: -0.2,
    height: 1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Page titles: 24sp Manrope Bold.
  static const TextStyle pageTitle = TextStyle(
    fontFamily: displayFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: _primaryText,
    letterSpacing: -0.3,
    height: 1.25,
  );

  /// Section titles: 18sp Manrope SemiBold.
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: displayFont,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: _primaryText,
    letterSpacing: -0.2,
    height: 1.3,
  );

  /// Card headings: 16sp Manrope SemiBold.
  static const TextStyle cardHeading = TextStyle(
    fontFamily: displayFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: _primaryText,
    letterSpacing: -0.1,
    height: 1.3,
  );

  // ---------------------------------------------------------------------------
  // DM Sans — Body, UI Controls, Forms, Labels (400, 500, 600, 700)
  // ---------------------------------------------------------------------------

  /// Primary body text: 14sp DM Sans Regular.
  static const TextStyle body = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: _primaryText,
    height: 1.45,
  );

  /// Emphasized body / transaction or task title: 14sp DM Sans Medium.
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: _primaryText,
    height: 1.4,
  );

  /// Secondary labels / metadata: 12sp DM Sans Regular.
  static const TextStyle secondaryLabel = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: _secondaryText,
    height: 1.35,
  );

  /// Medium secondary label / chip text: 12sp DM Sans Medium.
  static const TextStyle secondaryLabelMedium = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: _secondaryText,
    height: 1.3,
  );

  /// Button text: 14sp DM Sans SemiBold.
  static const TextStyle button = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  /// Builds the Flutter [TextTheme] integrated into [ThemeData].
  static TextTheme get textTheme => const TextTheme(
        displayLarge: financialDisplay,
        displayMedium: financialDisplay,
        displaySmall: financialMedium,
        headlineLarge: pageTitle,
        headlineMedium: pageTitle,
        headlineSmall: sectionTitle,
        titleLarge: sectionTitle,
        titleMedium: cardHeading,
        titleSmall: bodyMedium,
        bodyLarge: bodyMedium,
        bodyMedium: body,
        bodySmall: secondaryLabel,
        labelLarge: button,
        labelMedium: secondaryLabelMedium,
        labelSmall: secondaryLabel,
      );
}
