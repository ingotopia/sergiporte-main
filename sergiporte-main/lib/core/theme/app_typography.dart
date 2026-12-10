import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Typography of Sergiporte.
///
/// * Display (logo and main titles): Lexend Exa. It is a provisional, free
///   (SIL OFL 1.1) stand-in for the typeface of the Casa Baru reference poster,
///   which could not be identified with certainty (see docs/typography.md).
///   Changing [displayFamily] and the font entry in pubspec.yaml is enough to
///   swap it.
/// * Text: Plus Jakarta Sans (master brief, section 4.6).
///
/// Both families are variable fonts. Flutter does not reliably map
/// [FontWeight] onto the `wght` axis, so every style sets the axis explicitly
/// through `fontVariations`, and keeps [FontWeight] for semantics and for the
/// platform's bold-text setting.
abstract final class AppTypography {
  static const String displayFamily = 'LexendExa';
  static const String textFamily = 'PlusJakartaSans';

  /// Lexend Exa is drawn with generous spacing; headings tighten it (in em).
  static const double displayTracking = -0.035;

  /// Display style for the wordmark and main titles.
  static TextStyle display(
    double size, {
    double weight = 600,
    Color? colour,
    double height = 1.05,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontSize: size,
      fontWeight: nearestWeight(weight),
      fontVariations: <ui.FontVariation>[ui.FontVariation('wght', weight)],
      letterSpacing: size * displayTracking,
      height: height,
      color: colour,
    );
  }

  /// Text style for running text, labels and buttons.
  static TextStyle text(
    double size, {
    double weight = 400,
    Color? colour,
    double height = 1.45,
    FontStyle? fontStyle,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: textFamily,
      fontSize: size,
      fontWeight: nearestWeight(weight),
      fontVariations: <ui.FontVariation>[ui.FontVariation('wght', weight)],
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      height: height,
      color: colour,
    );
  }

  /// Maps a `wght` value (100 to 900) onto the closest [FontWeight].
  static FontWeight nearestWeight(double weight) {
    final int index = (weight / 100).round() - 1;
    return FontWeight.values[index < 0 ? 0 : (index > 8 ? 8 : index)];
  }

  /// Material text theme built from the two families.
  static TextTheme textTheme(Color ink) {
    return TextTheme(
      displayLarge: display(56, weight: 650, colour: ink),
      displayMedium: display(44, weight: 650, colour: ink),
      displaySmall: display(36, weight: 650, colour: ink),
      headlineLarge: display(32, colour: ink),
      headlineMedium: display(28, colour: ink),
      headlineSmall: display(24, colour: ink),
      titleLarge: text(20, weight: 700, colour: ink, height: 1.3),
      titleMedium: text(16, weight: 650, colour: ink, height: 1.35),
      titleSmall: text(14, weight: 650, colour: ink, height: 1.35),
      bodyLarge: text(16, colour: ink),
      bodyMedium: text(14, colour: ink),
      bodySmall: text(12, colour: ink),
      labelLarge: text(14, weight: 650, colour: ink, height: 1.2),
      labelMedium: text(12, weight: 650, colour: ink, height: 1.2),
      labelSmall: text(11, weight: 650, colour: ink, height: 1.2),
    );
  }
}
