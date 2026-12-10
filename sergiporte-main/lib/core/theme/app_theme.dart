import 'package:flutter/material.dart';

import 'app_colours.dart';
import 'app_typography.dart';

/// Material 3 theme of Sergiporte: the palette, the two typefaces and the
/// shared look of buttons, chips, navigation and messages
/// (docs/design_system.md). Components are styled here, not screen by
/// screen: square corners with a small radius, no shadows, red reserved for
/// brand elements and priority actions.
abstract final class AppTheme {
  static const BorderRadius radius = BorderRadius.all(Radius.circular(4));

  static ThemeData light() {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColours.red,
      onPrimary: AppColours.warmWhite,
      secondary: AppColours.darkRed,
      onSecondary: AppColours.cream,
      tertiary: AppColours.yellow,
      onTertiary: AppColours.ink,
      // Errors must never rely on colour alone (icon and text as well).
      error: AppColours.error,
      onError: AppColours.warmWhite,
      surface: AppColours.warmWhite,
      onSurface: AppColours.ink,
      onSurfaceVariant: AppColours.muted,
      outline: AppColours.border,
    );
    final TextTheme textTheme = AppTypography.textTheme(AppColours.ink);
    const Size touchTarget = Size(64, 48);
    const RoundedRectangleBorder shape = RoundedRectangleBorder(borderRadius: radius);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColours.cream,
      fontFamily: AppTypography.textFamily,
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColours.red,
          foregroundColor: AppColours.warmWhite,
          minimumSize: touchTarget,
          shape: shape,
          textStyle: AppTypography.text(15, weight: 650, height: 1.2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColours.red,
          side: const BorderSide(color: AppColours.red, width: 1.5),
          minimumSize: touchTarget,
          shape: shape,
          textStyle: AppTypography.text(15, weight: 650, height: 1.2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColours.darkRed,
          minimumSize: const Size(48, 48),
          textStyle: AppTypography.text(15, weight: 650, height: 1.2),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColours.warmWhite,
        indicatorColor: AppColours.yellow,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColours.warmWhite,
        selectedColor: AppColours.yellow,
        side: const BorderSide(color: AppColours.border),
        shape: shape,
        labelStyle: AppTypography.text(13, weight: 600, colour: AppColours.ink, height: 1.2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColours.ink,
        contentTextStyle: AppTypography.text(14, colour: AppColours.warmWhite),
      ),
      dividerTheme: const DividerThemeData(color: AppColours.border, thickness: 1, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColours.red,
        linearTrackColor: AppColours.cream,
      ),
      listTileTheme: const ListTileThemeData(iconColor: AppColours.darkRed),
    );
  }
}
