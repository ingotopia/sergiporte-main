import 'package:flutter/widgets.dart';

/// Sergiporte palette, as supplied by the project author in the concept study
/// ("Sergi porte." with the five stars and the mosaic).
///
/// Measured contrast ratios (WCAG 2.2):
/// * [warmWhite] on [red]: 5.54 (body text allowed).
/// * [cream] on [red]: 4.86 (body text allowed).
/// * [cream] on [darkRed]: 7.87.
/// * [ink] on [yellow]: 8.90.
/// * Nothing reaches 4.5 on [terracotta]: keep it decorative (mosaic,
///   illustrations) or behind large bold text only.
abstract final class AppColours {
  /// Vermelho: the dominant brand colour.
  static const Color red = Color(0xFFB93924);

  /// Terracota: decorative warm red.
  static const Color terracotta = Color(0xFFD64B2B);

  /// Vermelho escuro: depth, pressed states, secondary actions.
  static const Color darkRed = Color(0xFF81291E);

  /// Creme: light background and text on red.
  static const Color cream = Color(0xFFFAEADC);

  /// Branco quente: surfaces.
  static const Color warmWhite = Color(0xFFFFFBF5);

  /// Amarelo: highlight accent.
  static const Color yellow = Color(0xFFF3B94D);

  /// Preto: text.
  static const Color ink = Color(0xFF23231F);

  // State colours (docs/design_system.md, "Still to define"): proposals that
  // reach 4.5:1 on cream and warm white. States always carry an icon or a
  // text as well, never colour alone.

  /// Success: 5.45 on cream, 6.21 on warm white.
  static const Color success = Color(0xFF2E6B3A);

  /// Warning: 5.39 on cream, 6.14 on warm white.
  static const Color warning = Color(0xFF8A5300);

  /// Error, distinct from [darkRed]: 6.43 on cream, 7.33 on warm white.
  static const Color error = Color(0xFFA3201B);

  /// Secondary text: 5.32 on cream, 6.07 on warm white.
  static const Color muted = Color(0xFF6B5E55);

  /// Borders and dividers: 3.45 on cream (3:1 is the minimum for interface
  /// components).
  static const Color border = Color(0xFF8C7B6E);

  /// Disabled controls.
  static const Color disabled = Color(0xFF7A6D64);
}
