import 'package:compapp_design/src/theme/control_themes.dart';
import 'package:compapp_design/src/tokens/app_colors.dart';
import 'package:compapp_design/src/tokens/app_palette.dart';
import 'package:compapp_design/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// Material 3 themes built from the design tokens.
///
/// Both themes use an explicit [ColorScheme] (no seed), the [AppColors]
/// extension and the Compapp type scale, plus the component themes of the form
/// controls (buttons, chip, switch, text field), see `ControlThemes`.
abstract final class CompappTheme {
  static final ThemeData light = _build(
    brightness: Brightness.light,
    palette: AppPalette.light,
    colors: AppColors.light,
  );

  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    palette: AppPalette.dark,
    colors: AppColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required AppColors colors,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      // Token-mapped slots.
      surface: palette.air,
      surfaceContainerLowest: palette.clay,
      surfaceContainerHigh: palette.claySunken,
      onSurface: palette.ink,
      onSurfaceVariant: palette.inkMuted,
      outlineVariant: palette.line,
      primary: palette.iris,
      onPrimary: palette.onIris,
      primaryContainer: palette.irisSoft,
      error: palette.danger,
      errorContainer: palette.dangerSoft,
      // Filler slots, see the token table in AGENTS.md.
      onPrimaryContainer: palette.ink,
      secondary: palette.iris,
      onSecondary: palette.onIris,
      secondaryContainer: palette.irisSoft,
      onSecondaryContainer: palette.ink,
      tertiary: colors.emberInk,
      onTertiary: palette.onIris,
      tertiaryContainer: colors.emberSoft,
      onTertiaryContainer: palette.ink,
      onError: palette.onIris,
      onErrorContainer: palette.ink,
      surfaceDim: palette.claySunken,
      surfaceBright: palette.clay,
      surfaceContainerLow: palette.clay,
      surfaceContainer: palette.clay,
      surfaceContainerHighest: palette.claySunken,
      outline: palette.inkMuted,
      inverseSurface: palette.ink,
      onInverseSurface: palette.air,
      inversePrimary: palette.irisSoft,
      surfaceTint: Colors.transparent,
    );

    final textTheme = AppTypography.textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.bodyFamily,
      package: AppTypography.package,
      brightness: brightness,
      // Material's default is compact on desktop and the web, which would draw
      // every control 8 px shorter than its token height there.
      visualDensity: VisualDensity.standard,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.air,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: palette.ink),
      filledButtonTheme: ControlThemes.filledButton(colorScheme, textTheme),
      outlinedButtonTheme: ControlThemes.outlinedButton(colorScheme, textTheme),
      textButtonTheme: ControlThemes.textButton(colorScheme, textTheme),
      chipTheme: ControlThemes.chip(colorScheme, textTheme),
      switchTheme: ControlThemes.switchTheme(colorScheme),
      inputDecorationTheme: ControlThemes.inputDecoration(
        colorScheme,
        textTheme,
      ),
      textSelectionTheme: ControlThemes.textSelection(colorScheme),
      extensions: [colors],
    );
  }
}
